/// الأرقام في الواجهة: غربية 0–9 (قرار «نسبتي»)، ما عدا علامات الآيات في المصحف
/// فتبقى هندية ﴿١﴾ كما في المصاحف المطبوعة.
library;

const _indic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
const _eastern = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// يعرض [value] برقم غربي. نقطة واحدة لتغيير قرار الأرقام لاحقاً.
String digits(Object value) => value.toString();

/// أرقام هندية (٠–٩) — لعلامات الآيات فقط.
String arabicIndic(Object value) => value.toString().replaceAllMapped(
  RegExp(r'\d'),
  (m) => _indic[int.parse(m[0]!)],
);

/// يحوّل الأرقام الهندية والفارسية في إدخال المستخدم إلى غربية.
String normalizeDigits(String input) {
  final b = StringBuffer();
  for (final r in input.runes) {
    final ch = String.fromCharCode(r);
    final i = _indic.indexOf(ch);
    final j = _eastern.indexOf(ch);
    b.write(i >= 0 ? '$i' : (j >= 0 ? '$j' : ch));
  }
  return b.toString();
}
