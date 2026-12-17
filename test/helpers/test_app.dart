import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/app/app.dart';
import 'package:noor_wahuda/features/quran/data/quran_repository.dart';
import 'package:noor_wahuda/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يبني التطبيق الكامل على تخزين وهمي ونص القرآن التجريبي المدمج.
abstract final class TestApp {
  static Future<ProviderScope> build({
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final store = await SharedPreferences.getInstance();
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(store),
        quranRepositoryProvider.overrideWithValue(QuranRepository.sample()),
      ],
      child: const NoorWahudaApp(),
    );
  }

  /// يمرّر شاشة الإقلاع (2.6 ث + 0.25 ث انتقال) ويصل إلى الرئيسية.
  static Future<void> toHome(WidgetTester t) async {
    await t.pump(const Duration(seconds: 3));
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
  }
}
