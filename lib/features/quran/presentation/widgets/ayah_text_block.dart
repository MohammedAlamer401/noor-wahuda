import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/formatting/digits.dart';
import '../../data/quran_repository.dart';
import '../../domain/mushaf_pages.dart';

/// فقرة آيات متصلة (نص مصحف) تُفتح فيها قائمة الآية بالنقر، وتُعلَّم الآية المحدَّدة
/// والآيات ذات العلامات المرجعية. تملك مُستمعات النقر وتتخلص منها.
class AyahTextBlock extends StatefulWidget {
  const AyahTextBlock({
    super.key,
    required this.ayahs,
    required this.fontSize,
    required this.onAyahTap,
    this.selected,
    this.bookmarked = const {},
    this.playing,
  });

  final List<Ayah> ayahs;
  final double fontSize;
  final void Function(Ayah ayah) onAyahTap;

  /// الآية المحدَّدة (آخر موضع قراءة) كمفتاح سورة×1000+آية.
  final int? selected;

  /// مفاتيح الآيات ذات العلامات (سورة×1000+آية).
  final Set<int> bookmarked;

  /// مفتاح الآية التي يجري تشغيلها.
  final int? playing;

  @override
  State<AyahTextBlock> createState() => _AyahTextBlockState();
}

class _AyahTextBlockState extends State<AyahTextBlock> {
  final List<TapGestureRecognizer> _taps = [];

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

  @override
  Widget build(BuildContext context) {
    _disposeTaps();
    final p = context.palette;
    final spans = <InlineSpan>[];
    for (final a in widget.ayahs) {
      final key = a.surah * 1000 + a.number;
      final mark = quarterMarkAt(a.surah, a.number);
      if (mark != null) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: _QuarterMark(
              label: mark,
              hizb: isHizbStart(a.surah, a.number),
            ),
          ),
        );
        spans.add(const TextSpan(text: ' '));
      }
      final tap = TapGestureRecognizer()..onTap = () => widget.onAyahTap(a);
      _taps.add(tap);
      final highlighted = key == widget.playing
          ? p.primarySoft
          : key == widget.selected
          ? p.accentSoft
          : null;
      spans.add(
        TextSpan(
          text: '${a.text} ',
          recognizer: tap,
          style: highlighted == null
              ? null
              : TextStyle(backgroundColor: highlighted),
        ),
      );
      final marked = widget.bookmarked.contains(key);
      spans.add(
        TextSpan(
          text: '﴿${arabicIndic(a.number)}﴾${marked ? ' ✦' : ''} ',
          style: TextStyle(
            color: marked ? p.accent : p.primary,
            fontSize: widget.fontSize * .8,
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      textAlign: TextAlign.justify,
      style: context.text.quran(widget.fontSize),
    );
  }
}

/// علامة بداية حزب أو ربع حزب في الهامش المضمَّن، كما في المصحف المطبوع:
/// بداية الحزب بلون الذهب المملوء، وبقية الأرباع بحدّ فقط.
class _QuarterMark extends StatelessWidget {
  const _QuarterMark({required this.label, required this.hizb});

  final String label;
  final bool hizb;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      decoration: BoxDecoration(
        color: hizb ? p.accentSoft : null,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.accent, width: hizb ? 1.4 : 1),
      ),
      child: Text(
        '۞ $label',
        style: AppTextStyles.style(
          12,
          hizb ? FontWeight.w800 : FontWeight.w600,
          color: p.accent,
        ),
      ),
    );
  }
}
