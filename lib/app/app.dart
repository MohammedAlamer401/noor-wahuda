import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/reminders/application/reminder_controller.dart';
import '../features/settings/data/settings_repository.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import '../core/widgets/settings_kit.dart';
import 'web_chrome_stub.dart' if (dart.library.js_interop) 'web_chrome_web.dart';

const String kAppName = 'نور وهدى';

class NoorWahudaApp extends ConsumerWidget {
  const NoorWahudaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsProvider.select((s) => s.themeMode));
    // يبدأ مزامنة التذكيرات مع الخادم عند كل فتح للتطبيق.
    ref.read(reminderControllerProvider);
    return MaterialApp.router(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: applyGlassTheme(AppTheme.light()),
      darkTheme: applyGlassTheme(AppTheme.dark()),
      themeMode: themeMode,
      builder: (context, child) {
        // الهوية الزجاجية: خلفية متدرجة خلف كل الصفحات، وشريط الحالة يتبع وضع التطبيق.
        SettingsStyle.glass = true;
        final theme = Theme.of(context);
        setAppChrome(GlassBackdrop.topHex(theme.brightness == Brightness.dark, theme.colorScheme.primary));
        return GlassBackdrop(child: child ?? const SizedBox.shrink());
      },
      routerConfig: ref.watch(routerProvider),
      // العربية فقط؛ الاتجاه RTL يأتي من اللغة تلقائياً.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
