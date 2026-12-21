import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/formatting/digits.dart';
import '../../data/quran_repository.dart';
import '../../domain/mushaf_pages.dart';

/// فقرة آيات متصلة (نص مصحف) تُفتح فيها قائمة الآية بالنقر، وتُعلَّم الآية المحدَّدة
/// والآيات ذات العلامات المرجعية. تملك مُستمعات النقر وتتخلص منها.
/// وعلى يمين الفقرة (هامش المصحف) تظهر علامات «حزب» و«ثمن» وأخواتها عند سطر الآية التي تبدأ بها.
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

/// عرض عمود علامات الهامش وقطر الميدالية.
const double _kMarginWidth = 40;
const double _kMedal = 36;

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
    // موضع أول حرف من كل آية لها علامة هامش داخل النص الكامل.
    final markOffsets = <(int, MushafMark)>[];
    var offset = 0;
    for (final a in widget.ayahs) {
      final key = a.surah * 1000 + a.number;
      final mark = markAt(a.surah, a.number);
      if (mark != null) markOffsets.add((offset, mark));
      final tap = TapGestureRecognizer()..onTap = () => widget.onAyahTap(a);
      _taps.add(tap);
      final highlighted = key == widget.playing
          ? p.primarySoft
          : key == widget.selected
          ? p.accentSoft
          : null;
      final body = '${a.text} ';
      spans.add(
        TextSpan(
          text: body,
          recognizer: tap,
          style: highlighted == null
              ? null
              : TextStyle(backgroundColor: highlighted),
        ),
      );
      offset += body.length;
      final marked = widget.bookmarked.contains(key);
      final number = '﴿${arabicIndic(a.number)}﴾${marked ? ' ✦' : ''} ';
      spans.add(
        TextSpan(
          text: number,
          style: TextStyle(
            color: marked ? p.accent : p.primary,
            fontSize: widget.fontSize * .8,
          ),
        ),
      );
      offset += number.length;
    }
    final root = TextSpan(children: spans);
    final style = context.text.quran(widget.fontSize);
    final text = Text.rich(root, textAlign: TextAlign.justify, style: style);
    if (markOffsets.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(start: _kMarginWidth),
        child: text,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth - _kMarginWidth;
        final painter = TextPainter(
          text: TextSpan(
            style: DefaultTextStyle.of(context).style.merge(style),
            children: spans,
          ),
          textDirection: Directionality.of(context),
          textAlign: TextAlign.justify,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: width);
        final medals = <Widget>[];
        for (final (at, mark) in markOffsets) {
          final pos = TextPosition(offset: at);
          final top = painter.getOffsetForCaret(pos, Rect.zero).dy;
          final line = painter.getFullHeightForCaret(pos, Rect.zero);
          medals.add(
            PositionedDirectional(
              start: 0,
              top: top + line / 2 - _kMedal / 2,
              child: _MarginMedal(mark: mark),
            ),
          );
        }
        painter.dispose();
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: _kMarginWidth),
              child: text,
            ),
            ...medals,
          ],
        );
      },
    );
  }
}

/// ميدالية الهامش كما في المصحف المطبوع: إطار ذهبي مزدوج وكلمة العلامة داخله.
class _MarginMedal extends StatelessWidget {
  const _MarginMedal({required this.mark});

  final MushafMark mark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (word, sub) = switch (mark.kind) {
      MarkKind.hizb => ('حزب', digits(mark.hizb ?? '')),
      MarkKind.rub => ('ربع', ''),
      MarkKind.nisf => ('نصف', ''),
      MarkKind.thalatha => ('٣/٤', ''),
      MarkKind.thumn => ('ثمن', ''),
    };
    final big = mark.kind == MarkKind.hizb;
    return Container(
      width: _kMedal,
      height: _kMedal,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: big ? p.accentSoft : null,
        border: Border.all(color: p.accent, width: big ? 2 : 1.2),
      ),
      child: Container(
        margin: const EdgeInsets.all(2.5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: p.accent.withValues(alpha: .6), width: .8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word,
                style: AppTextStyles.style(
                  word.length > 3 ? 10 : 11,
                  FontWeight.w800,
                  color: p.accent,
                ).copyWith(height: 1.1),
              ),
              if (sub.isNotEmpty)
                Text(
                  sub,
                  style: AppTextStyles.style(
                    9,
                    FontWeight.w700,
                    color: p.accent,
                  ).copyWith(height: 1),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
