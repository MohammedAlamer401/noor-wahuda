import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../quran/application/reader_prefs.dart';
import '../../quran/data/quran_repository.dart';
import '../../quran/domain/mushaf_pages.dart';
import '../../quran/domain/surah_meta.dart';
import '../data/tafsir_repository.dart';

Future<void> showTafsirSheet(BuildContext context, int surah, int ayah) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .75,
      minChildSize: .4,
      maxChildSize: .95,
      builder: (_, controller) =>
          TafsirSheet(surah: surah, ayah: ayah, controller: controller),
    ),
  );
}

class TafsirSheet extends ConsumerStatefulWidget {
  const TafsirSheet({
    super.key,
    required this.surah,
    required this.ayah,
    this.controller,
  });

  final int surah;
  final int ayah;
  final ScrollController? controller;

  @override
  ConsumerState<TafsirSheet> createState() => _TafsirSheetState();
}

class _TafsirSheetState extends ConsumerState<TafsirSheet> {
  late AyahRef _ref = AyahRef(widget.surah, widget.ayah);

  void _move(AyahRef? to) {
    if (to != null) setState(() => _ref = to);
  }

  AyahRef? _prev() {
    if (_ref.ayah > 1) return AyahRef(_ref.surah, _ref.ayah - 1);
    if (_ref.surah > 1) {
      return AyahRef(_ref.surah - 1, surahByNumber(_ref.surah - 1).ayahCount);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sourceId = ref.watch(tafsirChoiceProvider);
    final source = tafsirSourceById(sourceId);
    final book = ref.watch(tafsirBookProvider(source.id));
    final ayahText = ref
        .read(quranRepositoryProvider)
        .text(_ref.surah, _ref.ayah);

    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'الآية السابقة',
              onPressed: _prev() == null ? null : () => _move(_prev()),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
            Expanded(
              child: Text(
                'سورة ${surahByNumber(_ref.surah).name} — الآية ${digits(_ref.ayah)}',
                textAlign: TextAlign.center,
                style: context.text.screenTitle,
              ),
            ),
            IconButton(
              tooltip: 'الآية التالية',
              onPressed: nextAyah(_ref.surah, _ref.ayah) == null
                  ? null
                  : () => _move(nextAyah(_ref.surah, _ref.ayah)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
          ],
        ),
        if (ayahText != null)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              ayahText,
              textAlign: TextAlign.center,
              style: context.text.quran(22),
            ),
          ),
        const SizedBox(height: 4),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final s in kTafsirSources)
              ButtonSegment(value: s.id, label: Text(s.name)),
          ],
          selected: {source.id},
          onSelectionChanged: (s) =>
              ref.read(tafsirChoiceProvider.notifier).set(s.first),
        ),
        const SizedBox(height: 12),
        book.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) =>
              Text('تعذّر تحميل التفسير', style: context.text.caption),
          data: (b) => SelectableText(
            b.text(_ref.surah, _ref.ayah) ?? 'لا يوجد تفسير لهذه الآية.',
            style: AppTextStyles.style(
              17,
              FontWeight.w500,
              color: p.textPrimary,
              height: 2.0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${source.name} — ${source.author}. النص من مشروع Tanzil (tanzil.net).',
          style: context.text.caption,
        ),
      ],
    );
  }
}
