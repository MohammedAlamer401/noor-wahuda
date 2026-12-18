import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/app_svg_icon.dart';
import '../../core/widgets/settings_kit.dart';
import '../../core/widgets/theme_color_sync.dart';
import '../audio/presentation/mini_player.dart';

/// الصدفة الرئيسية مع شريط التنقل السفلي (وثيقة الدراسة §19):
/// الرئيسية، القرآن، الاستماع، الأذكار، المزيد.
///
/// الاتجاه RTL يجعل «الرئيسية» أول عنصر من اليمين تلقائياً.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const destinations = [
    NavigationDestination(
      icon: AppSvgIcon(AppSvgIcons.home, muted: true),
      selectedIcon: AppSvgIcon(AppSvgIcons.home),
      label: 'الرئيسية',
    ),
    NavigationDestination(
      icon: AppSvgIcon(AppSvgIcons.quran, muted: true),
      selectedIcon: AppSvgIcon(AppSvgIcons.quran),
      label: 'القرآن',
    ),
    NavigationDestination(
      icon: AppSvgIcon(AppSvgIcons.audio, muted: true),
      selectedIcon: AppSvgIcon(AppSvgIcons.audio),
      label: 'الاستماع',
    ),
    NavigationDestination(
      icon: AppSvgIcon(AppSvgIcons.adhkar, muted: true),
      selectedIcon: AppSvgIcon(AppSvgIcons.adhkar),
      label: 'الأذكار',
    ),
    NavigationDestination(
      icon: AppSvgIcon(AppSvgIcons.more, muted: true),
      selectedIcon: AppSvgIcon(AppSvgIcons.more),
      label: 'المزيد',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ThemeColorSync(
      child: Scaffold(
        body: SafeArea(bottom: false, child: navigationShell),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            GlassNavBar(
              selectedIndex: navigationShell.currentIndex,
              destinations: destinations,
              onDestinationSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
