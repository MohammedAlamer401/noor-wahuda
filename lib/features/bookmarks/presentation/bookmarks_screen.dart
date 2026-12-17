import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../quran/data/quran_repository.dart';
import '../../quran/domain/surah_meta.dart';
import '../application/bookmarks_controller.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(quranRepositoryProvider);
    final marks = ref.watch(bookmarksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('العلامات المرجعية')),
      body: marks.isEmpty
          ? const EmptyState(
              icon: AppSvgIcons.bookmark,
              title: 'لا توجد علامات بعد',
              message: 'اضغط على أي آية أثناء القراءة لحفظها هنا.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: marks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final b = marks[i];
                final ayahs = repo.ayahs(b.surah);
                final text = b.ayah <= ayahs.length
                    ? ayahs[b.ayah - 1].text
                    : null;
                return Card(
                  child: ListTile(
                    onTap: () =>
                        context.push(AppRoutes.reader(b.surah, ayah: b.ayah)),
                    leading: const AppSvgIcon(AppSvgIcons.bookmark, size: 26),
                    title: Text(
                      'سورة ${surahByNumber(b.surah).name} — الآية ${digits(b.ayah)}',
                    ),
                    subtitle: text == null
                        ? null
                        : Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: IconButton(
                      tooltip: 'إزالة',
                      icon: const AppSvgIcon(AppSvgIcons.delete, size: 22),
                      onPressed: () => ref
                          .read(bookmarksProvider.notifier)
                          .toggle(b.surah, b.ayah),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
