import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/screen_header.dart';
import '../../settings/data/settings_repository.dart';
import '../data/reciters.dart';

/// اختيار القارئ (محفوظ محلياً). التشغيل غير موصول عمداً حتى تُحسم مصادر الصوت
/// وتراخيصها (وثيقة الدراسة، المرحلة 0).
class AudioScreen extends ConsumerWidget {
  const AudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final selected = ref.watch(settingsProvider.select((s) => s.reciterId));
    final reciter = reciterById(selected);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const ScreenHeader(
          title: 'التلاوة الصوتية',
          subtitle: 'استمع وحمّل التلاوات بدون إنترنت',
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'القارئ الحالي',
                    style: AppTextStyles.style(
                      12,
                      FontWeight.w700,
                      color: p.onAccentSoft,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  reciter.name,
                  style: context.text.screenTitle.copyWith(fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                Text(reciter.style, style: context.text.caption),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'التشغيل الصوتي يُفعَّل بعد اعتماد مصادر الصوت وتراخيصها.',
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('تشغيل'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Text(
              'اختر القارئ',
              style: context.text.cardTitle.copyWith(fontSize: 16),
            ),
            const Spacer(),
            Text('برواية حفص عن عاصم', style: context.text.caption),
          ],
        ),
        const SizedBox(height: 8),
        for (final r in kReciters) ...[
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: r.id == selected ? p.primary : p.border,
                width: r.id == selected ? 1.5 : 1,
              ),
            ),
            child: ListTile(
              onTap: () => ref.read(settingsProvider.notifier).setReciter(r.id),
              leading: AppSvgIcon(
                AppSvgIcons.audio,
                size: 30,
                muted: r.id != selected,
              ),
              title: Text(r.name),
              subtitle: Text(r.style),
              trailing: r.id == selected
                  ? Icon(Icons.check_circle_rounded, color: p.primary)
                  : null,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
