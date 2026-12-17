import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/hifz/application/hifz_controller.dart';
import 'package:noor_wahuda/features/hifz/domain/hifz.dart';
import 'package:noor_wahuda/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 6, 20, 15);

  test('review due logic', () {
    expect(isDueForReview(const HifzEntry(HifzStatus.learning), now), isFalse);
    expect(isDueForReview(const HifzEntry(HifzStatus.memorized), now), isTrue);
    expect(
      isDueForReview(
        HifzEntry(HifzStatus.memorized, lastReview: DateTime(2026, 6, 14)),
        now,
      ),
      isFalse,
    );
    expect(
      isDueForReview(
        HifzEntry(HifzStatus.memorized, lastReview: DateTime(2026, 6, 13, 23)),
        now,
      ),
      isTrue,
    );
    expect(
      overdueDays(
        HifzEntry(HifzStatus.memorized, lastReview: DateTime(2026, 6, 10)),
        now,
      ),
      3,
    );
  });

  test('summary counts ayahs of memorized surahs', () {
    final s = summarize({
      1: const HifzEntry(HifzStatus.memorized),
      112: HifzEntry(HifzStatus.memorized, lastReview: DateTime(2026, 6, 20)),
      2: const HifzEntry(HifzStatus.learning),
    }, now);
    expect(s.memorizedSurahs, 2);
    expect(s.memorizedAyahs, 7 + 4);
    expect(s.learning, 1);
    expect(s.due, 1);
  });

  test('controller persists and reviews', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final c = make();
    final n = c.read(hifzProvider.notifier)..clock = () => now;
    await n.markReviewed(1); // لا أثر لسورة غير محفوظة
    expect(c.read(hifzProvider), isEmpty);
    await n.setStatus(1, HifzStatus.memorized);
    await n.markReviewed(1);
    expect(c.read(hifzProvider)[1]!.lastReview, now);
    await n.setStatus(
      1,
      HifzStatus.learning,
    ); // تغيير الحالة لا يمسح تاريخ المراجعة
    expect(c.read(hifzProvider)[1]!.lastReview, now);

    final again = make();
    expect(again.read(hifzProvider)[1]!.status, HifzStatus.learning);
    await again.read(hifzProvider.notifier).setStatus(1, HifzStatus.none);
    expect(make().read(hifzProvider), isEmpty);
  });
}
