import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/text/arabic_normalizer.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/screen_header.dart';
import '../application/reader_prefs.dart';
import '../../tafsir/data/tafsir_repository.dart';
import '../data/quran_repository.dart';
import '../domain/surah_meta.dart';

enum _Mode { surahs, juz }

enum _Scope { ayahs, tafsir }

class QuranScreen extends ConsumerStatefulWidget {
  const QuranScreen({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  final _search = TextEditingController();
  _Mode _mode = _Mode.surahs;
  _Scope _scope = _Scope.ayahs;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(quranRepositoryProvider);
    final q = normalizeArabic(_query);
    final searching = q.isNotEmpty;

    final surahHits = searching
        ? kSurahs
              .where(
                (s) =>
                    normalizeArabic(s.name).contains(q) ||
                    s.number.toString() == q,
              )
              .toList()
        : const <SurahMeta>[];
    final ayahHits = searching && _scope == _Scope.ayahs
        ? repo.search(_query).take(50).toList()
        : const <Ayah>[];
    final tafsirBook = searching && _scope == _Scope.tafsir
        ? ref.watch(tafsirBookProvider(ref.watch(tafsirChoiceProvider)))
        : null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(
                title: 'القرآن الكريم',
                subtitle: '114 سورة · 30 جزءًا · 604 صفحة',
              ),
              const SizedBox(height: 12),
              SearchBar(
                controller: _search,
                hintText: 'ابحث عن سورة أو آية',
                leading: const Padding(
                  padding: EdgeInsetsDirectional.only(start: 4),
                  child: AppSvgIcon(AppSvgIcons.search, size: 22),
                ),
                trailing: [
                  if (searching)
                    IconButton(
                      tooltip: 'مسح',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
                ],
                onChanged: (v) => setState(() => _query = v),
              ),
              if (searching) ...[
                const SizedBox(height: 12),
                SegmentedButton<_Scope>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: _Scope.ayahs,
                      label: Text('في الآيات'),
                    ),
                    ButtonSegment(
                      value: _Scope.tafsir,
                      label: Text('في التفسير'),
                    ),
                  ],
                  selected: {_scope},
                  onSelectionChanged: (s) => setState(() => _scope = s.first),
                ),
              ],
              if (!searching) ...[
                const SizedBox(height: 12),
                SegmentedButton<_Mode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: _Mode.surahs, label: Text('السور')),
                    ButtonSegment(value: _Mode.juz, label: Text('الأجزاء')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: searching
              ? _scope == _Scope.tafsir
                    ? _TafsirResults(book: tafsirBook!, query: _query)
                    : _SearchResults(surahHits: surahHits, ayahHits: ayahHits)
              : _mode == _Mode.surahs
              ? const _SurahList()
              : const _JuzList(),
        ),
      ],
    );
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: kSurahs.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) => SurahTile(surah: kSurahs[i]),
    );
  }
}

class SurahTile extends StatelessWidget {
  const SurahTile({super.key, required this.surah});

  final SurahMeta surah;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: () => context.push(AppRoutes.reader(surah.number)),
        leading: NumberBadge(digits(surah.number)),
        title: Text(
          'سورة ${surah.name}',
          style: context.text.cardTitle.copyWith(fontSize: 16),
        ),
        subtitle: Text(
          '${surah.typeLabel} • ${digits(surah.ayahCount)} آية • صفحة ${digits(surah.startPage)}',
        ),
        trailing: const Icon(Icons.chevron_left_rounded),
      ),
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: kJuzStarts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final j = kJuzStarts[i];
        final s = surahByNumber(j.surah);
        return Card(
          child: ListTile(
            onTap: () => context.push(AppRoutes.reader(j.surah, ayah: j.ayah)),
            leading: NumberBadge(digits(j.juz), gold: true),
            title: Text(
              'الجزء ${digits(j.juz)}',
              style: context.text.cardTitle.copyWith(fontSize: 16),
            ),
            subtitle: Text('يبدأ من سورة ${s.name} — الآية ${digits(j.ayah)}'),
            trailing: const Icon(Icons.chevron_left_rounded),
          ),
        );
      },
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.surahHits, required this.ayahHits});

  final List<SurahMeta> surahHits;
  final List<Ayah> ayahHits;

  @override
  Widget build(BuildContext context) {
    if (surahHits.isEmpty && ayahHits.isEmpty) {
      return const EmptyState(
        icon: AppSvgIcons.search,
        title: 'لا توجد نتائج',
        message: 'جرّب كلمة أخرى، أو ابحث في التفسير.',
      );
    }
    final p = context.palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (surahHits.isNotEmpty) ...[
          Text('السور', style: context.text.cardTitle),
          const SizedBox(height: 8),
          for (final s in surahHits) ...[
            SurahTile(surah: s),
            const SizedBox(height: 8),
          ],
        ],
        if (ayahHits.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('الآيات', style: context.text.cardTitle),
          const SizedBox(height: 8),
          for (final a in ayahHits) ...[
            Card(
              child: ListTile(
                onTap: () =>
                    context.push(AppRoutes.reader(a.surah, ayah: a.number)),
                title: Text(
                  a.text,
                  style: context.text.quran(20).copyWith(color: p.textPrimary),
                ),
                subtitle: Text(
                  'سورة ${surahByNumber(a.surah).name} • الآية ${digits(a.number)}',
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class _TafsirResults extends StatelessWidget {
  const _TafsirResults({required this.book, required this.query});

  final AsyncValue<TafsirBook> book;
  final String query;

  @override
  Widget build(BuildContext context) {
    return book.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const EmptyState(
        icon: AppSvgIcons.info,
        title: 'تعذّر تحميل التفسير',
      ),
      data: (b) {
        final hits = b.search(query);
        if (hits.isEmpty) {
          return const EmptyState(
            icon: AppSvgIcons.search,
            title: 'لا توجد نتائج في التفسير',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          itemCount: hits.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (_, i) {
            final h = hits[i];
            return Card(
              child: ListTile(
                onTap: () =>
                    context.push(AppRoutes.reader(h.surah, ayah: h.ayah)),
                title: Text(
                  h.text,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'سورة ${surahByNumber(h.surah).name} • الآية ${digits(h.ayah)}',
                ),
              ),
            );
          },
        );
      },
    );
  }
}
