import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/khatma/application/khatma_controller.dart';
import 'package:noor_wahuda/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('plan is stored locally and survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final now = DateTime(2026, 12, 17, 9);
    final first = make();
    expect(first.read(khatmaProvider), isNull);
    await first.read(khatmaProvider.notifier).start(30, now: now);
    await first.read(khatmaProvider.notifier).addPages(5, now: now);

    final second = make();
    final plan = second.read(khatmaProvider)!;
    expect(plan.days, 30);
    expect(plan.pagesRead, 5);
    expect(plan.pagesToday(now), 5);

    await second.read(khatmaProvider.notifier).clear();
    expect(make().read(khatmaProvider), isNull);
  });

  test('a corrupted stored plan is ignored instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'khatma_plan': '{not json'});
    final prefs = await SharedPreferences.getInstance();
    final c = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    expect(c.read(khatmaProvider), isNull);
  });
}
