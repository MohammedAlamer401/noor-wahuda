import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/screen_header.dart';
import '../../quran/domain/surah_meta.dart';
import '../application/hifz_controller.dart';
import '../domain/hifz.dart';

String _statusLabel(HifzStatus s) => switch (s) {
  HifzStatus.none => 'لم أبدأ',
  HifzStatus.learning => 'أحفظها الآن',
  HifzStatus.memorized => 'محفوظة',
};

class HifzScreen extends ConsumerStatefulWidget {
  const HifzScreen({super.key});

  @override
  ConsumerState<HifzScreen> createState() => _HifzScreenState();
}

class _HifzScreenState extends ConsumerState<HifzScreen> {
  bool _dueOnly = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final entries = ref.watch(hifzProvider);
    final now = DateTime.now();
    final sum = summarize(entries, now);
    final list = [
      for (final s in kSurahs)
        if (!_dueOnly ||
            isDueForReview(
              entries[s.number] ?? const HifzEntry(HifzStatus.none),
              now,
            ))
          s,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('الحفظ والمراجعة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('محفوظك من القرآن', style: context.text.cardTitle),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: sum.fraction,
                      minHeight: 10,
                      color: p.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${digits(sum.memorizedSurahs)} سورة • ${digits(sum.memorizedAyahs)} آية من ${digits(6236)}',
                    style: context.text.label,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'قيد الحفظ: ${digits(sum.learning)} • تحتاج مراجعة: ${digits(sum.due)}',
                    style: context.text.caption,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            value: _dueOnly,
            onChanged: (v) => setState(() => _dueOnly = v),
            title: const Text('المستحقة للمراجعة فقط'),
            subtitle: Text(
              'تُعدّ السورة مستحقة بعد ${digits(kReviewIntervalDays)} أيام من آخر مراجعة',
            ),
          ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'لا توجد سور مستحقة للمراجعة الآن 🎉',
                  style: context.text.label,
                ),
              ),
            ),
          for (final s in list)
            _SurahRow(
              surah: s,
              entry: entries[s.number] ?? const HifzEntry(HifzStatus.none),
              now: now,
            ),
        ],
      ),
    );
  }
}

class _SurahRow extends ConsumerWidget {
  const _SurahRow({
    required this.surah,
    required this.entry,
    required this.now,
  });

  final SurahMeta surah;
  final HifzEntry entry;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final due = isDueForReview(entry, now);
    final last = entry.lastReview;
    final detail = switch (entry.status) {
      HifzStatus.memorized when last == null => 'محفوظة — لم تُراجَع بعد',
      HifzStatus.memorized =>
        due
            ? 'تحتاج مراجعة (تأخّرت ${digits(overdueDays(entry, now))} يومًا)'
            : 'راجعتها قبل ${digits(DateTime(now.year, now.month, now.day).difference(DateTime(last!.year, last.month, last.day)).inDays)} يومًا',
      _ => _statusLabel(entry.status),
    };
    return Card(
      child: ListTile(
        onTap: () => _edit(context, ref),
        leading: NumberBadge(
          digits(surah.number),
          gold: entry.status == HifzStatus.memorized,
        ),
        title: Text('سورة ${surah.name}'),
        subtitle: Text(detail, style: TextStyle(color: due ? p.warning : null)),
        trailing: Icon(
          switch (entry.status) {
            HifzStatus.memorized =>
              due ? Icons.update_rounded : Icons.check_circle_rounded,
            HifzStatus.learning => Icons.edit_note_rounded,
            HifzStatus.none => Icons.circle_outlined,
          },
          color: due
              ? p.warning
              : (entry.status == HifzStatus.none ? p.textSecondary : p.success),
        ),
      ),
    );
  }

  void _edit(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'سورة ${surah.name}',
                style: context.text.screenTitle,
              ),
            ),
            for (final s in HifzStatus.values)
              ListTile(
                leading: Icon(
                  entry.status == s
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: context.palette.primary,
                ),
                title: Text(_statusLabel(s)),
                onTap: () {
                  ref.read(hifzProvider.notifier).setStatus(surah.number, s);
                  Navigator.of(sheet).pop();
                },
              ),
            if (entry.status == HifzStatus.memorized)
              ListTile(
                leading: const Icon(Icons.done_all_rounded),
                title: const Text('راجعتها اليوم'),
                onTap: () {
                  ref.read(hifzProvider.notifier).markReviewed(surah.number);
                  Navigator.of(sheet).pop();
                },
              ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('افتح في المصحف'),
              onTap: () {
                Navigator.of(sheet).pop();
                context.push(AppRoutes.reader(surah.number));
              },
            ),
          ],
        ),
      ),
    );
  }
}
