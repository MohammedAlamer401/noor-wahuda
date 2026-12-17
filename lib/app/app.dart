import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/reminders/application/reminder_controller.dart';
import '../features/settings/data/settings_repository.dart';
import 'router.dart';
import 'theme/app_theme.dart';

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
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: ref.watch(routerProvider),
      // العربية فقط؛ الاتجاه RTL يأتي من اللغة تلقائياً.
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
