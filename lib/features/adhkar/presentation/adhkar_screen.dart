import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/screen_header.dart';
import '../application/dhikr_counts_controller.dart';
import '../data/adhkar_data.dart';

class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({super.key});

  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen> {
  String _category = kAdhkarCategories.first;

  @override
  Widget build(BuildContext context) {
    final counts = ref.watch(dhikrCountsProvider);
    final items = kAdhkar.where((d) => d.category == _category).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const ScreenHeader(
          title: 'الأذكار',
          subtitle: 'تُصفَّر العدادات تلقائيًا كل يوم',
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in kAdhkarCategories) ...[
                ChoiceChip(
                  label: Text(c),
                  selected: c == _category,
                  onSelected: (_) => setState(() => _category = c),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final d in items) ...[
          _DhikrCard(dhikr: d, count: counts[d.id] ?? 0),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 4),
        Text(
          'مجموعة أولية من الأذكار؛ تُراجَع وتُوثَّق مصادرها قبل الإصدار.',
          style: context.text.caption,
        ),
      ],
    );
  }
}

class _DhikrCard extends ConsumerWidget {
  const _DhikrCard({required this.dhikr, required this.count});

  final Dhikr dhikr;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final done = count >= dhikr.target;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: done ? p.success : p.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(dhikrCountsProvider.notifier).increment(dhikr.id);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                dhikr.text,
                textAlign: TextAlign.center,
                style: context.text.quran(22).copyWith(height: 1.9),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (count / dhikr.target).clamp(0.0, 1.0),
                  minHeight: 6,
                  color: done ? p.success : p.accent,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${digits(count)} / ${digits(dhikr.target)}',
                    style: AppTextStyles.tabular(
                      AppTextStyles.style(
                        14,
                        FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  if (done) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: p.success,
                    ),
                  ],
                  const Spacer(),
                  TextButton.icon(
                    onPressed: count == 0
                        ? null
                        : () => ref
                              .read(dhikrCountsProvider.notifier)
                              .reset(dhikr.id),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('تصفير'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
