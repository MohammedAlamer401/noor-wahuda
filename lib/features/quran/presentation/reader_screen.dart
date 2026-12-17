import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../bookmarks/application/bookmarks_controller.dart';
import '../../bookmarks/data/bookmarks_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../application/last_read_controller.dart';
import '../data/quran_repository.dart';
import '../domain/surah_meta.dart';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.surah, this.initialAyah = 1});

  final int surah;
  final int initialAyah;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final List<TapGestureRecognizer> _taps = [];
  late int _surah = widget.surah.clamp(1, 114);
  late int _selected = widget.initialAyah;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(lastReadProvider.notifier).set(_surah, _selected);
    });
  }

  void _disposeTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _disposeTaps();
    super.dispose();
  }

  void _goTo(int surah) {
    setState(() {
      _surah = surah;
      _selected = 1;
    });
    ref.read(lastReadProvider.notifier).set(surah, 1);
  }

  void _showAyahActions(Ayah a) {
    setState(() => _selected = a.number);
    ref.read(lastReadProvider.notifier).set(a.surah, a.number);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AyahActionsSheet(ayah: a),
    );
  }

  void _showFontSheet() => showModalBottomSheet<void>(
    context: context,
    builder: (_) => const _FontSizeSheet(),
  );

  @override
  Widget build(BuildContext context) {
    _disposeTaps();
    final p = context.palette;
    final repo = ref.watch(quranRepositoryProvider);
    final fontSize = ref.watch(settingsProvider.select((s) => s.fontSize));
    final bookmarks = ref.watch(bookmarksProvider);
    final meta = surahByNumber(_surah);
    final ayahs = repo.ayahs(_surah);
    final showBasmala = _surah != 1 && _surah != 9;

    final spans = <InlineSpan>[];
    for (final a in ayahs) {
      final tap = TapGestureRecognizer()..onTap = () => _showAyahActions(a);
      _taps.add(tap);
      spans.add(
        TextSpan(
          text: '${a.text} ',
          recognizer: tap,
          style: a.number == _selected
              ? TextStyle(backgroundColor: p.accentSoft)
              : null,
        ),
      );
      // علامة الآية بأرقام هندية كما في المصحف، ونجمة ذهبية للآية المعلَّمة.
      final marked = bookmarks.contains(Bookmark(a.surah, a.number));
      spans.add(
        TextSpan(
          text: '﴿${arabicIndic(a.number)}﴾${marked ? ' ✦' : ''} ',
          style: TextStyle(
            color: marked ? p.accent : p.primary,
            fontSize: fontSize * .8,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('سورة ${meta.name}'),
        actions: [
          IconButton(
            tooltip: 'حجم الخط',
            icon: const AppSvgIcon(AppSvgIcons.textSize, size: 24),
            onPressed: _showFontSheet,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '${meta.typeLabel} • ${digits(meta.ayahCount)} آية • صفحة ${digits(meta.startPage)}',
              style: context.text.caption,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: p.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.accent.withValues(alpha: .6)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(meta.typeLabel, style: context.text.caption),
                        Text(
                          'سُورَةُ ${meta.name}',
                          style: AppTextStyles.style(
                            21,
                            FontWeight.w700,
                            color: p.primaryDark,
                          ),
                        ),
                        Text(
                          '${digits(meta.ayahCount)} آيات',
                          style: context.text.caption,
                        ),
                      ],
                    ),
                  ),
                  if (showBasmala && ayahs.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        textAlign: TextAlign.center,
                        style: context.text.quran(fontSize),
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (ayahs.isEmpty)
                    _MissingTextNotice(surah: meta)
                  else
                    Text.rich(
                      TextSpan(children: spans),
                      textAlign: TextAlign.justify,
                      style: context.text.quran(fontSize),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _surah < 114 ? () => _goTo(_surah + 1) : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('السورة التالية'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _surah > 1 ? () => _goTo(_surah - 1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('السورة السابقة'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MissingTextNotice extends StatelessWidget {
  const _MissingTextNotice({required this.surah});

  final SurahMeta surah;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSvgIcon(AppSvgIcons.info, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'نص سورة ${surah.name} لم يُضف بعد. يُضاف النص الكامل من مصدر معتمد وموثّق (انظر assets/data/README.md) بعد مراجعته والتحقق منه.',
              style: AppTextStyles.style(
                14,
                FontWeight.w500,
                color: p.onAccentSoft,
                height: 1.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahActionsSheet extends ConsumerWidget {
  const _AyahActionsSheet({required this.ayah});

  final Ayah ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marked = ref
        .watch(bookmarksProvider)
        .contains(Bookmark(ayah.surah, ayah.number));
    final name = surahByNumber(ayah.surah).name;

    Widget soon(String label) => ListTile(
      enabled: false,
      leading: const Icon(Icons.hourglass_empty_rounded),
      title: Text(label),
      trailing: const Text('قريبًا'),
    );

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'سورة $name — الآية ${digits(ayah.number)}',
                style: context.text.screenTitle,
              ),
            ),
            ListTile(
              leading: AppSvgIcon(AppSvgIcons.bookmark, muted: !marked),
              title: Text(marked ? 'إزالة العلامة' : 'حفظ كعلامة مرجعية'),
              onTap: () {
                ref
                    .read(bookmarksProvider.notifier)
                    .toggle(ayah.surah, ayah.number);
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('نسخ الآية'),
              onTap: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text: '${ayah.text} ﴿${arabicIndic(ayah.number)}﴾ [$name]',
                  ),
                );
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
            soon('عرض التفسير'),
            soon('الترجمة'),
            soon('مشاركة كبطاقة'),
          ],
        ),
      ),
    );
  }
}

class _FontSizeSheet extends ConsumerWidget {
  const _FontSizeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(settingsProvider.select((s) => s.fontSize));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('حجم الخط', style: context.text.screenTitle),
            Slider(
              min: kMinFontSize,
              max: kMaxFontSize,
              divisions: (kMaxFontSize - kMinFontSize).round(),
              label: digits(size.round()),
              value: size,
              onChanged: ref.read(settingsProvider.notifier).setFontSize,
            ),
            Center(
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                style: context.text.quran(size),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
