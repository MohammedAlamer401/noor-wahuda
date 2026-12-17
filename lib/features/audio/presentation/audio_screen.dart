import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/text/arabic_normalizer.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/screen_header.dart';
import '../../quran/domain/surah_meta.dart';
import '../../settings/data/settings_repository.dart';
import '../application/playback_controller.dart';
import '../application/reciter_library.dart';

/// الاستماع: اختيار القارئ وتشغيل أي سورة (بثّ مباشر ويحتاج إنترنت).
class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  String _query = '';

  void _pickReciter() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ReciterSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reciter = ref.watch(currentReciterProvider);
    final playing = ref.watch(playbackProvider);
    final q = normalizeArabic(_query);
    final list = [
      for (final s in kSurahs)
        if (q.isEmpty ||
            normalizeArabic(s.name).contains(q) ||
            s.number.toString() == q)
          s,
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(
                title: 'التلاوة الصوتية',
                subtitle: 'السورة كاملة متصلة — يحتاج اتصالًا بالإنترنت',
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  onTap: _pickReciter,
                  leading: const AppSvgIcon(AppSvgIcons.audio, size: 30),
                  title: Text(reciter.name),
                  subtitle: Text('${reciter.style} • برواية حفص عن عاصم'),
                  trailing: TextButton(
                    onPressed: _pickReciter,
                    child: const Text('تغيير'),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SearchBar(
                hintText: 'ابحث عن سورة',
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
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final s = list[i];
              final current = playing.active && playing.surah == s.number;
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: current ? p.primary : p.border,
                    width: current ? 1.5 : 1,
                  ),
                ),
                child: ListTile(
                  onTap: () =>
                      ref.read(playbackProvider.notifier).play(s.number),
                  leading: NumberBadge(digits(s.number), gold: current),
                  title: Text(
                    'سورة ${s.name}',
                    style: context.text.cardTitle.copyWith(fontSize: 16),
                  ),
                  subtitle: Text('${s.typeLabel} • ${digits(s.ayahCount)} آية'),
                  trailing: Icon(
                    current && playing.playing
                        ? Icons.graphic_eq_rounded
                        : Icons.play_circle_outline_rounded,
                    color: p.primary,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReciterSheet extends ConsumerWidget {
  const _ReciterSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider.select((s) => s.reciterId));
    final all = ref.watch(allRecitersProvider);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('اختر القارئ', style: context.text.screenTitle),
                  ),
                  FilledButton.tonalIcon(
                    // الثيم يجعل الأزرار بعرض كامل؛ داخل Row نحتاج عرضًا طبيعيًا.
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                    ),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => const _AddReciterSheet(),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('إضافة قارئ'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final r in all)
                    ListTile(
                      onTap: () {
                        ref.read(settingsProvider.notifier).setReciter(r.id);
                        Navigator.of(context).pop();
                      },
                      leading: Icon(
                        r.id == selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: context.palette.primary,
                      ),
                      title: Text(r.name),
                      subtitle: Text(
                        r.isCustom ? '${r.style} • أضفته أنت' : r.style,
                      ),
                      trailing: r.isCustom
                          ? IconButton(
                              tooltip: 'حذف من قائمتي',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () => ref
                                  .read(customRecitersProvider.notifier)
                                  .remove(r.id),
                            )
                          : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// قائمة قرّاء mp3quran.net (حفص عن عاصم، مصحف كامل) للبحث والإضافة.
final _remoteRecitersProvider = FutureProvider.autoDispose<List<RemoteReciter>>(
  (ref) async {
    final res = await http
        .get(Uri.parse('https://mp3quran.net/api/v3/ayat_timing/reads'))
        .timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw StateError('reads ${res.statusCode}');
    final out = <RemoteReciter>[];
    for (final e in jsonDecode(res.body) as List<dynamic>) {
      final m = e as Map<String, dynamic>;
      final rewaya = (m['rewaya'] as String?) ?? '';
      // رواية حفص وحدها: ترقيم الآيات في الروايات الأخرى يختلف عن مصحف التطبيق.
      if (!rewaya.contains('حفص') || m['soar_count'] != 114) continue;
      out.add(
        RemoteReciter(
          m['id'] as int,
          (m['name'] as String).trim(),
          rewaya,
          m['folder_url'] as String,
        ),
      );
    }
    return out;
  },
);

class _AddReciterSheet extends ConsumerStatefulWidget {
  const _AddReciterSheet();

  @override
  ConsumerState<_AddReciterSheet> createState() => _AddReciterSheetState();
}

class _AddReciterSheetState extends ConsumerState<_AddReciterSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final remote = ref.watch(_remoteRecitersProvider);
    final mine = ref.watch(allRecitersProvider);
    final q = normalizeArabic(_q);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('إضافة قارئ', style: context.text.screenTitle),
                  Text(
                    'مئات القرّاء من mp3quran.net — يحتاج إنترنت',
                    style: context.text.caption,
                  ),
                  const SizedBox(height: 8),
                  SearchBar(
                    hintText: 'ابحث باسم القارئ',
                    onChanged: (v) => setState(() => _q = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: remote.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'تعذّر تحميل قائمة القرّاء — تحقق من الإنترنت.',
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: () =>
                              ref.invalidate(_remoteRecitersProvider),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (list) {
                  final shown = [
                    for (final r in list)
                      if (q.isEmpty || normalizeArabic(r.name).contains(q)) r,
                  ];
                  if (shown.isEmpty) {
                    return const Center(child: Text('لا نتائج'));
                  }
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (_, i) {
                      final r = shown[i];
                      final has = mine.any((x) => x.id == 'mq${r.read}');
                      return ListTile(
                        title: Text(r.name),
                        subtitle: Text('${r.rewaya} • تسجيل ${r.variant}'),
                        trailing: has
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: context.palette.primary,
                              )
                            : const Icon(Icons.add_circle_outline_rounded),
                        onTap: has
                            ? null
                            : () async {
                                final nav = Navigator.of(context);
                                final reciter = r.toReciter();
                                await ref
                                    .read(customRecitersProvider.notifier)
                                    .add(reciter);
                                await ref
                                    .read(settingsProvider.notifier)
                                    .setReciter(reciter.id);
                                nav.pop();
                              },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
