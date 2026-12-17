import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/quran/domain/mushaf_pages.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

void main() {
  test('pageOf and first ayah of known pages', () {
    expect(pageOf(1, 1), 1);
    expect(pageOf(2, 1), 2);
    expect(pageOf(2, 255), 42); // آية الكرسي في صفحة 42 من المصحف المدني
    expect(pageOf(114, 6), 604);
    expect(firstAyahOfPage(604), const AyahRef(112, 1));
  });

  test('the 604 pages tile the whole Quran with no gap or overlap', () {
    final all = <AyahRef>[
      for (var p = 1; p <= kTotalPages; p++) ...ayahsOnPage(p),
    ];
    expect(all.length, 6236);
    expect(all.first, const AyahRef(1, 1));
    expect(all.last, const AyahRef(114, 6));
    // كل آية بعد سابقتها مباشرة بترتيب المصحف.
    for (var i = 1; i < all.length; i++) {
      expect(
        nextAyah(all[i - 1].surah, all[i - 1].ayah),
        all[i],
        reason: 'عند ${all[i]}',
      );
    }
    // كل سورة تبدأ في صفحتها المسجَّلة.
    for (final s in kSurahs) {
      expect(pageOf(s.number, 1), s.startPage, reason: 'سورة ${s.number}');
    }
  });

  test('juz lookup', () {
    expect(juzOf(1, 1), 1);
    expect(juzOf(2, 141), 1);
    expect(juzOf(2, 142), 2);
    expect(juzOf(78, 1), 30);
    expect(juzOf(114, 6), 30);
    expect(juzOfPage(604), 30);
  });
}
