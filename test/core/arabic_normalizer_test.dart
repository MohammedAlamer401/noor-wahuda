import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/core/formatting/digits.dart';
import 'package:noor_wahuda/core/text/arabic_normalizer.dart';

void main() {
  group('normalizeArabic', () {
    test('removes diacritics and tatweel', () {
      expect(normalizeArabic('إِيَّاكَ'), 'اياك');
      expect(normalizeArabic('الــلّٰه'), 'الله');
    });

    test('unifies alef forms, taa marbuta, yaa and hamza carriers', () {
      expect(normalizeArabic('أحمد إبراهيم آدم'), 'احمد ابراهيم ادم');
      expect(normalizeArabic('مدرسة'), 'مدرسه');
      expect(normalizeArabic('موسى'), 'موسي');
      expect(normalizeArabic('مؤمن سائل'), 'مومن سايل');
    });

    test('converts Arabic-Indic digits and collapses whitespace', () {
      expect(normalizeArabic('  سورة   ١١٢ '), 'سوره 112');
    });
  });

  group('digits', () {
    test('UI numbers are Western', () => expect(digits(604), '604'));

    test(
      'ayah markers use Arabic-Indic digits',
      () => expect(arabicIndic(112), '١١٢'),
    );

    test('normalizeDigits handles Arabic-Indic and Persian digits', () {
      expect(normalizeDigits('١٢٣ ۴۵۶ 789'), '123 456 789');
    });
  });
}
