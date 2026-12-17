import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../data/settings_repository.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('المظهر', style: context.text.cardTitle.copyWith(fontSize: 16)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              for (final m in ThemeMode.values)
                ButtonSegment(value: m, label: Text(themeModeLabel(m))),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) => n.setThemeMode(v.first),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'حجم خط القرآن',
                style: context.text.cardTitle.copyWith(fontSize: 16),
              ),
              const Spacer(),
              Text(digits(s.fontSize.round()), style: context.text.cardTitle),
            ],
          ),
          Slider(
            min: kMinFontSize,
            max: kMaxFontSize,
            divisions: (kMaxFontSize - kMinFontSize).round(),
            value: s.fontSize,
            onChanged: n.setFontSize,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
                textAlign: TextAlign.center,
                style: context.text.quran(s.fontSize),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
