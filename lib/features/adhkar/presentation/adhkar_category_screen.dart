import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/dhikr_counts_controller.dart';
import '../data/adhkar_repository.dart';

class AdhkarCategoryScreen extends ConsumerWidget {
  const AdhkarCategoryScreen({super.key, required this.categoryId});

  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(adhkarRepositoryProvider);
    final counts = ref.watch(dhikrCountsProvider);
    return repo.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: AppSvgIcons.info,
          title: 'تعذّر تحميل الأذكار',
        ),
      ),
      data: (r) {
        final cat = r.byId(categoryId);
        if (cat == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: AppSvgIcons.info,
              title: 'الفئة غير موجودة',
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(cat.name, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: cat.items.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              if (i == cat.items.length) {
                return Text(
                  'المصدر: حصن المسلم — سعيد بن علي بن وهف القحطاني.',
                  style: context.text.caption,
                );
              }
              final d = cat.items[i];
              return _DhikrCard(
                dhikr: d,
                counterKey: cat.counterKey(d),
                count: counts[cat.counterKey(d)] ?? 0,
              );
            },
          ),
        );
      },
    );
  }
}

class _DhikrCard extends ConsumerWidget {
  const _DhikrCard({
    required this.dhikr,
    required this.counterKey,
    required this.count,
  });

  final Dhikr dhikr;
  final String counterKey;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final done = count >= dhikr.count;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: done ? p.success : p.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.selectionClick();
          ref.read(dhikrCountsProvider.notifier).increment(counterKey);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                dhikr.text,
                textAlign: TextAlign.center,
                style: AppTextStyles.style(
                  18,
                  FontWeight.w500,
                  color: p.textPrimary,
                  height: 2.0,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (count / dhikr.count).clamp(0.0, 1.0),
                  minHeight: 6,
                  color: done ? p.success : p.accent,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${digits(count)} / ${digits(dhikr.count)}',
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
                              .reset(counterKey),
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
