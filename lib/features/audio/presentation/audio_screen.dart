import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../../core/text/arabic_normalizer.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/screen_header.dart';
import '../../quran/domain/surah_meta.dart';
import '../../settings/data/settings_repository.dart';
import '../application/playback_controller.dart';
import '../data/reciters.dart';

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
    showDragHandle: true,
    builder: (_) => const _ReciterSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final reciter = reciterById(
      ref.watch(settingsProvider.select((s) => s.reciterId)),
    );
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
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text('اختر القارئ', style: context.text.screenTitle),
            ),
            for (final r in kReciters)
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
                subtitle: Text(r.style),
              ),
          ],
        ),
      ),
    );
  }
}
