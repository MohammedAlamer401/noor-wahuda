import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/quran/domain/mushaf_pages.dart';
import 'package:noor_wahuda/features/quran/domain/mushaf_pages.g.dart';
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

  test('علامات الهامش: حزب وأرباعه وأثمانه، ولا تتكرر على آية واحدة', () {
    expect(markAt(33, 31)?.kind, MarkKind.hizb);
    expect(markAt(33, 31)?.hizb, 43);
    expect(markAt(33, 51)?.kind, MarkKind.rub);
    expect(markAt(33, 60)?.kind, MarkKind.nisf);
    expect(markAt(33, 5), isNull);
    // ثمن واحد داخل كل ربع، ولا يقع على بداية ربع.
    final thumns = [
      for (final k in kThumnStarts) markAt(k ~/ 1000, k % 1000)?.kind,
    ];
    expect(thumns.length, 240);
    expect(thumns.every((k) => k == MarkKind.thumn), isTrue);
  });
}
