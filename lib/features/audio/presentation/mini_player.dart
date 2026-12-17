import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../quran/domain/surah_meta.dart';
import '../../settings/data/settings_repository.dart';
import '../application/playback_controller.dart';
import '../data/reciters.dart';

/// شريط تشغيل مصغّر يظهر أثناء التلاوة (في الصدفة وفي شاشة القراءة).
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(playbackProvider);
    if (!s.active) return const SizedBox.shrink();
    final p = context.palette;
    final ctrl = ref.read(playbackProvider.notifier);
    final reciter = reciterById(
      ref.watch(settingsProvider.select((x) => x.reciterId)),
    );

    return Material(
      color: p.primarySoft,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.border)),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'سورة ${surahByNumber(s.surah).name} — الآية ${digits(s.ayah)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style(
                      14,
                      FontWeight.w700,
                      color: p.primaryDark,
                    ),
                  ),
                  Text(
                    s.error ?? reciter.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.caption.copyWith(
                      color: s.error == null ? null : p.error,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'الآية السابقة',
              onPressed: ctrl.previous,
              icon: const Icon(Icons.skip_next_rounded),
            ),
            SizedBox(
              width: 48,
              height: 48,
              child: s.loading
                  ? const Padding(
                      padding: EdgeInsets.all(13),
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : IconButton.filled(
                      tooltip: s.playing ? 'إيقاف مؤقت' : 'تشغيل',
                      onPressed: ctrl.toggle,
                      icon: Icon(
                        s.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
            ),
            IconButton(
              tooltip: 'الآية التالية',
              onPressed: ctrl.next,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
            IconButton(
              tooltip: 'إغلاق',
              onPressed: ctrl.stop,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
