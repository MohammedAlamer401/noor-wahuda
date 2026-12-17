import '../formatting/digits.dart';

final _tashkeel = RegExp(r'[ؐ-ًؚ-ٰٟۖ-ۭـ]');

/// تطبيع النص العربي للبحث (نفس قواعد «نسبتي» §12.2):
/// أ إ آ ٱ ← ا، ة ← ه، ى ← ي، ؤ ← و، ئ ← ي، حذف التشكيل والتطويل،
/// الأرقام الهندية ← غربية، توحيد المسافات، والحروف اللاتينية صغيرة.
String normalizeArabic(String input) {
  var s = normalizeDigits(input).replaceAll(_tashkeel, '');
  s = s
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .toLowerCase();
  return s.replaceAll(RegExp(r'\s+'), ' ').trim();
}
