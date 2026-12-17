import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../quran/domain/surah_meta.dart';

enum _CardStyle { green, night, cream }

class _Tone {
  const _Tone(this.label, this.gradient, this.text, this.accent);

  final String label;
  final List<Color> gradient;
  final Color text;
  final Color accent;
}

const _tones = {
  _CardStyle.green: _Tone(
    'أخضر',
    [Color(0xFF0B6B54), Color(0xFF0B4F40)],
    Color(0xFFFFF8E7),
    Color(0xFFE2C777),
  ),
  _CardStyle.night: _Tone(
    'ليلي',
    [Color(0xFF12283C), Color(0xFF0A1A2A)],
    Color(0xFFF1F5F9),
    Color(0xFFC9A24B),
  ),
  _CardStyle.cream: _Tone(
    'فاتح',
    [Color(0xFFFFFBF0), Color(0xFFF3E9CF)],
    Color(0xFF123B30),
    Color(0xFF9C7A22),
  ),
};

/// معاينة بطاقة الآية ومشاركتها كصورة (أو نسخ النص).
Future<void> showAyahCardSheet(
  BuildContext context, {
  required int surah,
  required int ayah,
  required String text,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AyahCardSheet(surah: surah, ayah: ayah, text: text),
  );
}

class _AyahCardSheet extends StatefulWidget {
  const _AyahCardSheet({
    required this.surah,
    required this.ayah,
    required this.text,
  });

  final int surah;
  final int ayah;
  final String text;

  @override
  State<_AyahCardSheet> createState() => _AyahCardSheetState();
}

class _AyahCardSheetState extends State<_AyahCardSheet> {
  final _boundaryKey = GlobalKey();
  _CardStyle _style = _CardStyle.green;

  String get _plainText =>
      '﴿${widget.text}﴾ [${surahByNumber(widget.surah).name}: ${widget.ayah}]\nتطبيق نور وهدى';

  Uint8List? _png;
  bool _rendering = false;

  @override
  void initState() {
    super.initState();
    _scheduleRender();
  }

  /// نجهّز الصورة مسبقًا: iOS يشترط أن تبدأ المشاركة مباشرة بعد اللمسة،
  /// فلو انتظرنا رسم الصورة وقتها لرفض Safari فتح نافذة المشاركة.
  void _scheduleRender() {
    _png = null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _rendering) return;
      _rendering = true;
      try {
        final boundary =
            _boundaryKey.currentContext?.findRenderObject()
                as RenderRepaintBoundary?;
        if (boundary == null) {
          return;
        }
        final image = await boundary.toImage(pixelRatio: 3);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        if (mounted && data != null) {
          setState(() => _png = data.buffer.asUint8List());
        }
      } catch (e) {
        debugPrint('card render failed: $e');
      } finally {
        _rendering = false;
      }
    });
  }

  Future<void> _shareImage() async {
    final bytes = _png;
    if (bytes == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'noor-wahuda-ayah.png',
            ),
          ],
          fileNameOverrides: const ['noor-wahuda-ayah.png'],
        ),
      );
    } catch (e) {
      debugPrint('share image failed: $e');
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'تعذّرت مشاركة الصورة على هذا الجهاز؛ جرّب «مشاركة كنص».',
          ),
        ),
      );
    }
  }

  Future<void> _shareText() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await SharePlus.instance.share(ShareParams(text: _plainText));
    } catch (e) {
      debugPrint('share text failed: $e');
      await Clipboard.setData(ClipboardData(text: _plainText));
      messenger.showSnackBar(
        const SnackBar(
          content: Text('تعذّرت المشاركة فنُسخ النص؛ الصقه في أي تطبيق.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = _tones[_style]!;
    final name = surahByNumber(widget.surah).name;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<_CardStyle>(
              showSelectedIcon: false,
              segments: [
                for (final e in _tones.entries)
                  ButtonSegment(value: e.key, label: Text(e.value.label)),
              ],
              selected: {_style},
              onSelectionChanged: (s) {
                setState(() => _style = s.first);
                _scheduleRender();
              },
            ),
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: FittedBox(
                child: RepaintBoundary(
                  key: _boundaryKey,
                  child: Container(
                    width: 360,
                    height: 450,
                    padding: const EdgeInsets.fromLTRB(28, 26, 28, 22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: tone.gradient,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '﷽',
                          style: TextStyle(
                            fontFamily: AppTextStyles.quranFontFamily,
                            fontSize: 30,
                            color: tone.accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(height: 1.5, width: 70, color: tone.accent),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(
                                width: 304,
                                child: Text(
                                  '﴿${widget.text}﴾',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: AppTextStyles.quranFontFamily,
                                    fontSize: 26,
                                    height: 2.1,
                                    color: tone.text,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Text(
                          'سورة $name — الآية ${digits(widget.ayah)}',
                          style: AppTextStyles.style(
                            15,
                            FontWeight.w700,
                            color: tone.accent,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'نور وهدى • القرآن الكريم',
                          style: AppTextStyles.style(
                            12,
                            FontWeight.w500,
                            color: tone.text.withValues(alpha: .7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _png == null ? null : _shareImage,
              icon: const Icon(Icons.ios_share_rounded),
              label: Text(_png == null ? 'جارٍ تجهيز الصورة…' : 'مشاركة كصورة'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareText,
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('مشاركة كنص'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: _plainText));
                      messenger.showSnackBar(
                        const SnackBar(content: Text('تم نسخ النص')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('نسخ النص'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
