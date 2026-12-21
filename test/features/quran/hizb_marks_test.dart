import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/quran/domain/mushaf_pages.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

void main() {
  test('240 ربعًا، وبداية كل جزء هي بداية حزب', () {
    for (final j in kJuzStarts) {
      expect(isHizbStart(j.surah, j.ayah), isTrue, reason: 'الجزء ${j.juz}');
      expect(quarterMarkAt(j.surah, j.ayah), 'الحزب ${(j.juz - 1) * 2 + 1}');
    }
    expect(hizbOf(1, 1), 1);
    expect(hizbOf(114, 6), 60);
    expect(quarterOf(114, 6), 240);
  });

  test('تسميات الأرباع داخل الحزب الواحد', () {
    // الحزب 43 يبدأ 33:31 ثم الربع 33:51.
    expect(quarterMarkAt(33, 31), 'الحزب 43');
    expect(quarterMarkAt(33, 51), 'ربع الحزب');
    expect(quarterMarkAt(33, 60), 'نصف الحزب');
    expect(quarterMarkAt(33, 40), isNull);
    expect(hizbOf(33, 40), 43);
  });
}
