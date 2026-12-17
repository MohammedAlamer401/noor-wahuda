import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../quran/domain/surah_meta.dart';
import '../application/khatma_controller.dart';
import '../domain/khatma_plan.dart';

class KhatmaScreen extends ConsumerWidget {
  const KhatmaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(khatmaProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('الختمة والورد اليومي')),
      body: plan == null ? const _CreatePlan() : _PlanView(plan: plan),
    );
  }
}

class _CreatePlan extends ConsumerStatefulWidget {
  const _CreatePlan();

  @override
  ConsumerState<_CreatePlan> createState() => _CreatePlanState();
}

class _CreatePlanState extends ConsumerState<_CreatePlan> {
  int _days = 30;

  @override
  Widget build(BuildContext context) {
    final daily = (kTotalPages / _days).ceil();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('ختمة جديدة', style: context.text.screenTitle),
        const SizedBox(height: 4),
        Text(
          'اختر مدة الختمة وسيُحسب وردك اليومي تلقائيًا.',
          style: context.text.caption,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final d in const [30, 60, 90])
              ChoiceChip(
                label: Text('${digits(d)} يومًا'),
                selected: _days == d,
                onSelected: (_) => setState(() => _days = d),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text('مدة مخصصة', style: context.text.cardTitle),
            const Spacer(),
            Text('${digits(_days)} يومًا', style: context.text.cardTitle),
          ],
        ),
        Slider(
          min: 5,
          max: 365,
          divisions: 360,
          value: _days.toDouble().clamp(5, 365),
          onChanged: (v) => setState(() => _days = v.round()),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const AppSvgIcon(AppSvgIcons.flag, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'وردك اليومي: ${digits(daily)} صفحة (من أصل ${digits(kTotalPages)} صفحة)',
                    style: context.text.cardTitle,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => ref.read(khatmaProvider.notifier).start(_days),
          child: const Text('ابدأ الختمة'),
        ),
      ],
    );
  }
}

class _PlanView extends ConsumerWidget {
  const _PlanView({required this.plan});

  final KhatmaPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final now = DateTime.now();
    final n = ref.read(khatmaProvider.notifier);
    final target = plan.targetToday(now);
    final done = plan.pagesToday(now);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
              Text(
                plan.isComplete
                    ? 'تقبّل الله منك — اكتملت الختمة'
                    : 'نسبة الإنجاز',
                style: AppTextStyles.style(
                  13.5,
                  FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${digits((plan.progress * 100).round())}%',
                style: AppTextStyles.tabular(
                  AppTextStyles.style(
                    40,
                    FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: plan.progress,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  color: BrandColors.goldSoft,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${digits(plan.pagesRead)} من ${digits(kTotalPages)} صفحة • المتبقي ${digits(plan.remainingPages)}',
                style: AppTextStyles.style(
                  13.5,
                  FontWeight.w500,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ورد اليوم',
                  style: context.text.cardTitle.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'اليوم ${digits(plan.dayNumber(now))} من ${digits(plan.days)} • ${digits(plan.daysLeft(now))} يومًا متبقيًا',
                  style: context.text.caption,
                ),
                const SizedBox(height: 12),
                Text(
                  '${digits(done)} من ${digits(target)} صفحات',
                  style: context.text.cardTitle,
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: target == 0 ? 1 : (done / target).clamp(0.0, 1.0),
                    minHeight: 8,
                    color: p.accent,
                  ),
                ),
                if (plan.isBehind(now) && !plan.isComplete) ...[
                  const SizedBox(height: 8),
                  Text(
                    'تأخرت قليلًا عن الجدول؛ وُزّع المتبقي على الأيام القادمة بهدوء.',
                    style: AppTextStyles.style(
                      13,
                      FontWeight.w500,
                      color: p.warning,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: plan.isComplete ? null : () => n.addPages(1),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('تسجيل صفحة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: done == 0 ? null : () => n.addPages(-1),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(90, 52),
                      ),
                      child: const Text('تراجع'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () async {
            final ok = await confirmDialog(
              context,
              title: 'إنهاء الختمة الحالية؟',
              message: 'سيُحذف تقدم هذه الختمة من الجهاز.',
              confirmLabel: 'إنهاء',
              destructive: true,
            );
            if (ok) await n.clear();
          },
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('بدء ختمة جديدة'),
        ),
      ],
    );
  }
}
