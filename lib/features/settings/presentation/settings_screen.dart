import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/settings_kit.dart';
import '../data/settings_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);

    return SettingsPage(
      title: 'الإعدادات',
      children: [
        SettingsSection(
          title: 'المظهر',
          children: [
            const SettingsTile(icon: AppSvgIcons.theme, title: 'مظهر التطبيق'),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  for (final m in ThemeMode.values)
                    ButtonSegment(value: m, label: Text(themeModeLabel(m))),
                ],
                selected: {s.themeMode},
                onSelectionChanged: (v) => n.setThemeMode(v.first),
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'المصحف',
          children: [
            SettingsTile(
              icon: AppSvgIcons.textSize,
              title: 'حجم خط القرآن',
              value: digits(s.fontSize.round()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Slider(
                min: kMinFontSize,
                max: kMaxFontSize,
                divisions: (kMaxFontSize - kMinFontSize).round(),
                value: s.fontSize,
                onChanged: n.setFontSize,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
              child: Text(
                'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
                textAlign: TextAlign.center,
                style: context.text.quran(s.fontSize),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
