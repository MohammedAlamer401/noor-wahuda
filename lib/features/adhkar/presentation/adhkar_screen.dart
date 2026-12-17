import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/screen_header.dart';
import '../application/dhikr_counts_controller.dart';
import '../data/adhkar_repository.dart';

/// فهرس فئات الأذكار (حصن المسلم) مع بحث.
class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({super.key});

  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(adhkarRepositoryProvider);
    final counts = ref.watch(dhikrCountsProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(
                title: 'الأذكار',
                subtitle: 'من «حصن المسلم» • تُصفَّر العدادات تلقائيًا كل يوم',
              ),
              const SizedBox(height: 12),
              SearchBar(
                hintText: 'ابحث في الأذكار',
                leading: const Padding(
                  padding: EdgeInsetsDirectional.only(start: 4),
                  child: AppSvgIcon(AppSvgIcons.search, size: 22),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: repo.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const EmptyState(
              icon: AppSvgIcons.info,
              title: 'تعذّر تحميل الأذكار',
            ),
            data: (r) {
              final cats = r.search(_query);
              if (cats.isEmpty) {
                return const EmptyState(
                  icon: AppSvgIcons.search,
                  title: 'لا توجد نتائج',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                itemCount: cats.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final c = cats[i];
                  final done = c.items
                      .where((d) => (counts[c.counterKey(d)] ?? 0) >= d.count)
                      .length;
                  return Card(
                    child: ListTile(
                      onTap: () => context.push(AppRoutes.adhkarCategory(c.id)),
                      leading: NumberBadge(
                        digits(i + 1),
                        gold: done == c.items.length,
                      ),
                      title: Text(c.name),
                      subtitle: Text(
                        done == 0
                            ? '${digits(c.items.length)} ${c.items.length == 1 ? 'ذكر' : 'أذكار'}'
                            : 'أنجزت ${digits(done)} من ${digits(c.items.length)}',
                      ),
                      trailing: const Icon(Icons.chevron_left_rounded),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
