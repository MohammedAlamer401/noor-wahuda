import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/adhkar/presentation/adhkar_screen.dart';
import '../features/audio/presentation/audio_screen.dart';
import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/khatma/presentation/khatma_screen.dart';
import '../features/more/presentation/more_screen.dart';
import '../features/quran/presentation/quran_screen.dart';
import '../features/quran/presentation/reader_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/splash/presentation/splash_screen.dart';

/// لا توجد مسارات دخول أو تسجيل: الإقلاع ثم الرئيسية مباشرة.
abstract final class AppRoutes {
  static const splash = '/';

  static const home = '/home';
  static const quran = '/quran';
  static const audio = '/audio';
  static const adhkar = '/adhkar';
  static const more = '/more';

  static const bookmarks = '/more/bookmarks';
  static const khatma = '/more/khatma';
  static const settings = '/more/settings';

  static String reader(int surah, {int ayah = 1}) =>
      '/quran/surah/$surah?ayah=$ayah';
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  GoRoute fullScreen(String path, Widget Function() build) => GoRoute(
    path: path,
    parentNavigatorKey: _rootKey,
    builder: (_, _) => build(),
  );

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.quran,
                builder: (_, _) => const QuranScreen(),
                routes: [
                  // القراءة فوق شريط التنقل ليتفرغ النص.
                  GoRoute(
                    path: 'surah/:surah',
                    parentNavigatorKey: _rootKey,
                    builder: (_, state) => ReaderScreen(
                      surah: int.parse(state.pathParameters['surah']!),
                      initialAyah:
                          int.tryParse(
                            state.uri.queryParameters['ayah'] ?? '',
                          ) ??
                          1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.audio,
                builder: (_, _) => const AudioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.adhkar,
                builder: (_, _) => const AdhkarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (_, _) => const MoreScreen(),
                routes: [
                  fullScreen('bookmarks', BookmarksScreen.new),
                  fullScreen('khatma', KhatmaScreen.new),
                  fullScreen('settings', SettingsScreen.new),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
