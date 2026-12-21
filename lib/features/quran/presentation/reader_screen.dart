import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/screen/keep_awake_stub.dart'
    if (dart.library.js_interop) '../../../core/screen/keep_awake_web.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../audio/application/playback_controller.dart';
import '../../audio/presentation/mini_player.dart';
import '../../bookmarks/application/bookmarks_controller.dart';
import '../../bookmarks/data/bookmarks_repository.dart';
import '../../settings/data/settings_repository.dart';
import '../../share/presentation/ayah_card_sheet.dart';
import '../../tafsir/presentation/tafsir_sheet.dart';
import '../application/last_read_controller.dart';
import '../data/quran_repository.dart';
import '../domain/mushaf_pages.dart';
import '../domain/surah_meta.dart';
import 'go_to_sheet.dart';
import 'widgets/ayah_text_block.dart';

/// قارئ المصحف: 604 صفحة تُقلَّب أفقيًا، والنص متصل كما في المصحف.
class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.surah, this.initialAyah = 1});

  final int surah;
  final int initialAyah;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final int _surah = widget.surah.clamp(1, 114);
  late int _page = pageOf(
    _surah,
    widget.initialAyah.clamp(1, surahByNumber(_surah).ayahCount),
  );
  late final PageController _controller = PageController(
    initialPage: _page - 1,
  );
  int? _selected;

  @override
  void initState() {
    super.initState();
    // أثناء القراءة لا تنطفئ الشاشة من تلقاء نفسها حتى لو لم يلمسها القارئ.
    setKeepAwake(true);
    if (widget.initialAyah > 1) _selected = _surah * 1000 + widget.initialAyah;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(lastReadProvider.notifier).set(_surah, widget.initialAyah);
      }
    });
  }

  @override
  void dispose() {
    setKeepAwake(false);
    _controller.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _page = index + 1);
    final first = firstAyahOfPage(_page);
    ref.read(lastReadProvider.notifier).set(first.surah, first.ayah);
  }

  void _jumpTo(AyahRef r) {
    final page = pageOf(r.surah, r.ayah);
    setState(() => _selected = r.ayah == 1 ? null : r.key);
    ref.read(lastReadProvider.notifier).set(r.surah, r.ayah);
    if (page != _page) _controller.jumpToPage(page - 1);
  }

  Future<void> _openGoTo() async {
    final r = await showGoToSheet(context, currentPage: _page);
    if (r != null && mounted) _jumpTo(r);
  }

  void _showAyahActions(Ayah a) {
    setState(() => _selected = a.surah * 1000 + a.number);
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
    // أثناء التلاوة يتبع القارئ الآية الجارية.
    ref.listen(playbackProvider, (prev, next) {
      if (next.active &&
          (prev == null ||
              prev.ayah != next.ayah ||
              prev.surah != next.surah)) {
        final page = pageOf(next.surah, next.ayah);
        if (page != _page && _controller.hasClients) {
          _controller.animateToPage(
            page - 1,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      }
    });

    final first = firstAyahOfPage(_page);
    final meta = surahByNumber(first.surah);
    return Scaffold(
      appBar: AppBar(
        title: Text('سورة ${meta.name}'),
        actions: [
          IconButton(
            tooltip: 'انتقال إلى سورة أو جزء أو صفحة',
            icon: const Icon(Icons.explore_outlined),
            onPressed: _openGoTo,
          ),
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
              'الجزء ${digits(juzOfPage(_page))} • الحزب ${digits(hizbOf(first.surah, first.ayah))} • صفحة ${digits(_page)} من ${digits(kTotalPages)}',
              style: context.text.caption,
            ),
          ),
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: kTotalPages,
        onPageChanged: _onPageChanged,
        itemBuilder: (_, i) => _MushafPage(
          page: i + 1,
          selected: _selected,
          onAyahTap: _showAyahActions,
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}

class _MushafPage extends ConsumerWidget {
  const _MushafPage({
    required this.page,
    required this.selected,
    required this.onAyahTap,
  });

  final int page;
  final int? selected;
  final void Function(Ayah) onAyahTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final repo = ref.watch(quranRepositoryProvider);
    final fontSize = ref.watch(settingsProvider.select((s) => s.fontSize));
    final marked = {
      for (final b in ref.watch(bookmarksProvider)) b.surah * 1000 + b.ayah,
    };
    final playingKey = ref.watch(playbackProvider.select((s) => s.currentKey));

    // تجميع آيات الصفحة حسب السورة (قد تبدأ سورة جديدة في منتصف الصفحة).
    final groups = <int, List<int>>{};
    for (final r in ayahsOnPage(page)) {
      groups.putIfAbsent(r.surah, () => []).add(r.ayah);
    }

    final children = <Widget>[];
    for (final e in groups.entries) {
      final meta = surahByNumber(e.key);
      final ayahs = [
        for (final n in e.value)
          if (repo.text(e.key, n) case final t?) Ayah(e.key, n, t),
      ];
      if (e.value.first == 1) {
        children.add(
          _SurahBanner(
            meta: meta,
            showBasmala: e.key != 1 && e.key != 9 && ayahs.isNotEmpty,
          ),
        );
      }
      children.add(
        ayahs.isEmpty
            ? _MissingTextNotice(surah: meta)
            : AyahTextBlock(
                ayahs: ayahs,
                fontSize: fontSize,
                selected: selected,
                bookmarked: marked,
                playing: playingKey,
                onAyahTap: onAyahTap,
              ),
      );
      children.add(const SizedBox(height: 12));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(children: children),
          ),
        ),
        Center(
          child: Text(
            digits(page),
            style: AppTextStyles.tabular(
              AppTextStyles.style(14, FontWeight.w700, color: p.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}

class _SurahBanner extends StatelessWidget {
  const _SurahBanner({required this.meta, required this.showBasmala});

  final SurahMeta meta;
  final bool showBasmala;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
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
        if (showBasmala)
          Consumer(
            builder: (context, ref, _) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                style: context.text.quran(
                  ref.watch(settingsProvider.select((s) => s.fontSize)),
                ),
              ),
            ),
          ),
      ],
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
    // نغلق القائمة أولًا ثم نفتح الشاشة التالية على سياق الشاشة الأم.
    final host = Navigator.of(context);
    final parent = host.context;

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
              leading: const Icon(Icons.play_circle_outline_rounded),
              title: const Text('استماع من هذه الآية'),
              onTap: () {
                ref
                    .read(playbackProvider.notifier)
                    .play(ayah.surah, from: ayah.number);
                host.pop();
              },
            ),
            ListTile(
              leading: AppSvgIcon(AppSvgIcons.bookmark, muted: !marked),
              title: Text(marked ? 'إزالة العلامة' : 'حفظ كعلامة مرجعية'),
              onTap: () {
                ref
                    .read(bookmarksProvider.notifier)
                    .toggle(ayah.surah, ayah.number);
                host.pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('عرض التفسير'),
              onTap: () {
                host.pop();
                showTafsirSheet(parent, ayah.surah, ayah.number);
              },
            ),
            ListTile(
              leading: const Icon(Icons.ios_share_rounded),
              title: const Text('مشاركة كبطاقة'),
              onTap: () {
                host.pop();
                showAyahCardSheet(
                  parent,
                  surah: ayah.surah,
                  ayah: ayah.number,
                  text: ayah.text,
                );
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
                if (context.mounted) host.pop();
              },
            ),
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
