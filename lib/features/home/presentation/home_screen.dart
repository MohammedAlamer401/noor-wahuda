import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/date_formatter.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../audio/data/reciters.dart';
import '../../khatma/application/khatma_controller.dart';
import '../../khatma/domain/khatma_plan.dart';
import '../../quran/application/last_read_controller.dart';
import '../../quran/domain/surah_meta.dart';
import '../../settings/data/settings_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final now = DateTime.now();
    final last = ref.watch(lastReadProvider);
    final plan = ref.watch(khatmaProvider);
    final reciter = reciterById(
      ref.watch(settingsProvider.select((s) => s.reciterId)),
    );
    final surah = surahByNumber(last.surah);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kAppName,
                    style: AppTextStyles.style(
                      26,
                      FontWeight.w800,
                      color: p.primaryDark,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    '${greeting(now)} • ${formatLongDate(now)}',
                    style: context.text.caption,
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              tooltip: 'العلامات المرجعية',
              onPressed: () => context.push(AppRoutes.bookmarks),
              icon: const AppSvgIcon(AppSvgIcons.bookmark, size: 22),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // متابعة القراءة
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [BrandColors.primary, BrandColors.primaryDark],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: BrandColors.gold,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'آخر موضع قراءة',
                      style: AppTextStyles.style(
                        12,
                        FontWeight.w700,
                        color: const Color(0xFF3A2A06),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'صفحة ${digits(surah.startPage)}',
                    style: AppTextStyles.style(
                      12.5,
                      FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'سورة ${surah.name} — الآية ${digits(last.ayah)}',
                style: AppTextStyles.style(
                  22,
                  FontWeight.w700,
                  color: Colors.white,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: BrandColors.primary,
                      ),
                      onPressed: () => context.push(
                        AppRoutes.reader(last.surah, ayah: last.ayah),
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 20),
                      label: const Text('متابعة القراءة'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: .16),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context.go(AppRoutes.audio),
                      icon: const Icon(Icons.headphones_rounded, size: 20),
                      label: const Text('استمع الآن'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        const _SectionTitle('ورد اليوم'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: plan == null
                ? Row(
                    children: [
                      const AppSvgIcon(AppSvgIcons.flag, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'لم تبدأ ختمة بعد. حدّد وردك اليومي.',
                          style: context.text.body,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.khatma),
                        child: const Text('ابدأ'),
                      ),
                    ],
                  )
                : _WirdSummary(plan: plan, now: now),
          ),
        ),
        const SizedBox(height: 20),

        const _SectionTitle('القارئ'),
        Card(
          child: ListTile(
            onTap: () => context.go(AppRoutes.audio),
            leading: const AppSvgIcon(AppSvgIcons.audio, size: 30),
            title: Text(reciter.name),
            subtitle: Text(reciter.style),
            trailing: const Icon(Icons.chevron_left_rounded),
          ),
        ),
        const SizedBox(height: 20),

        const _SectionTitle('اختصارات'),
        Row(
          children: [
            _Shortcut(
              AppSvgIcons.quran,
              'القرآن',
              () => context.go(AppRoutes.quran),
            ),
            _Shortcut(
              AppSvgIcons.search,
              'البحث',
              () => context.go(AppRoutes.quran),
            ),
            _Shortcut(
              AppSvgIcons.adhkar,
              'الأذكار',
              () => context.go(AppRoutes.adhkar),
            ),
            _Shortcut(
              AppSvgIcons.flag,
              'الختمة',
              () => context.push(AppRoutes.khatma),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: AppTextStyles.style(
        16,
        FontWeight.w700,
        color: context.palette.textPrimary,
      ),
    ),
  );
}

class _WirdSummary extends StatelessWidget {
  const _WirdSummary({required this.plan, required this.now});

  final KhatmaPlan plan;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final target = plan.targetToday(now);
    final done = plan.pagesToday(now);
    final v = target == 0 ? 1.0 : (done / target).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('وِرد القراءة اليومي', style: context.text.cardTitle),
            const Spacer(),
            Text(
              '${digits((v * 100).round())}% مكتمل',
              style: AppTextStyles.style(
                12.5,
                FontWeight.w600,
                color: p.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${digits(done)} من ${digits(target)} صفحات',
          style: context.text.caption,
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 8,
            color: p.accent,
          ),
        ),
      ],
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(this.icon, this.label, this.onTap);

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: p.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.border),
                ),
                child: Center(child: AppSvgIcon(icon, size: 26)),
              ),
              const SizedBox(height: 6),
              Text(label, style: context.text.label),
            ],
          ),
        ),
      ),
    );
  }
}
