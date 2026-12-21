// يولّد من ملفات Tanzil الحرفية في tool/data:
//   * assets/data/tafsir_muyassar.json و tafsir_jalalayn.json
//   * lib/features/quran/domain/mushaf_pages.g.dart (بداية كل صفحة من الـ604)
//
// التشغيل:  dart run tool/build_tafsir_and_pages.dart
// يفشل عند أي اختلاف في الأعداد، ويقارن الصفحات والأجزاء ببيانات السور في التطبيق.
import 'dart:convert';
import 'dart:io';

import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

Never _fail(String m) {
  stderr.writeln('فشل: $m');
  exit(1);
}

Map<int, List<String>> _readTafsir(String path) {
  final out = <int, List<String>>{};
  for (final l in File(path).readAsLinesSync()) {
    final m = RegExp(r'^(\d+)\|(\d+)\|(.*)$').firstMatch(l);
    if (m == null) continue;
    final s = int.parse(m[1]!), a = int.parse(m[2]!);
    final list = out.putIfAbsent(s, () => []);
    if (a != list.length + 1) _fail('$path: ترتيب غير متسلسل عند $s:$a');
    final text = m[3]!.trim();
    if (text.isEmpty) _fail('$path: نص فارغ عند $s:$a');
    list.add(text);
  }
  if (out.length != 114) _fail('$path: ${out.length} سورة');
  var total = 0;
  for (final s in kSurahs) {
    final n = out[s.number]?.length ?? 0;
    if (n != s.ayahCount) _fail('$path: سورة ${s.number} فيها $n بدل ${s.ayahCount}');
    total += n;
  }
  if (total != 6236) _fail('$path: المجموع $total');
  return out;
}

void _writeTafsir(String id, String name, String author, String src, Map<int, List<String>> data) {
  final json = {
    'version': '1.0',
    'id': id,
    'name': name,
    'author': author,
    'source': 'Tanzil Project — $src — https://tanzil.net/trans/',
    'surahs': {for (final e in data.entries) '${e.key}': e.value},
  };
  File('assets/data/tafsir_$id.json').writeAsStringSync(const JsonEncoder.withIndent(null).convert(json));
}

/// عدد حروف الآية (الحروف الأصلية فقط دون التشكيل والعلامات الصغيرة).
int _letters(String t) => t.runes.where((r) => (r >= 0x0621 && r <= 0x064A) || r == 0x0671).length;

/// ثمن كل ربع حزب = أول آية يقترب عندها تراكم الحروف من نصف الربع.
/// تقريب محسوب لا بيانات مطبوعة؛ يُرجع مفاتيح (سورة×1000+آية) للأرباع التي فيها أكثر من آية.
List<int> _thumnStarts(List<int> quarterKeys) {
  final json = jsonDecode(File('assets/data/quran.json').readAsStringSync()) as Map<String, dynamic>;
  final surahs = (json['surahs'] as Map<String, dynamic>).map((k, v) => MapEntry(int.parse(k), List<String>.from(v as List)));
  final ayahs = <(int, int, int)>[]; // (مفتاح، حروف)
  for (var s = 1; s <= 114; s++) {
    final list = surahs[s]!;
    for (var a = 1; a <= list.length; a++) {
      ayahs.add((s * 1000 + a, _letters(list[a - 1]), 0));
    }
  }
  final out = <int>[];
  for (var q = 0; q < quarterKeys.length; q++) {
    final from = quarterKeys[q];
    final to = q + 1 < quarterKeys.length ? quarterKeys[q + 1] : 1 << 30;
    final inQ = ayahs.where((e) => e.$1 >= from && e.$1 < to).toList();
    if (inQ.length < 2) continue;
    final total = inQ.fold<int>(0, (t, e) => t + e.$2);
    var cum = 0, best = -1, bestDiff = 1 << 30;
    for (var i = 0; i < inQ.length; i++) {
      if (i > 0) {
        final diff = (cum * 2 - total).abs();
        if (diff < bestDiff) {
          bestDiff = diff;
          best = inQ[i].$1;
        }
      }
      cum += inQ[i].$2;
    }
    out.add(best);
  }
  return out;
}

void main() {
  _writeTafsir('muyassar', 'التفسير الميسر', 'مجمع الملك فهد لطباعة المصحف الشريف', 'ar.muyassar (Updated 2011-01-07)',
      _readTafsir('tool/data/tanzil-ar.muyassar.txt'));
  _writeTafsir('jalalayn', 'تفسير الجلالين', 'جلال الدين المحلي وجلال الدين السيوطي', 'ar.jalalayn (Updated 2010-12-01)',
      _readTafsir('tool/data/tanzil-ar.jalalayn.txt'));

  final xml = File('tool/data/tanzil-quran-data.xml').readAsStringSync();
  List<(int, int)> read(String tag, [String idx = 'index']) => [
        for (final m in RegExp('<$tag index="(\\d+)" sura="(\\d+)" aya="(\\d+)"').allMatches(xml))
          (int.parse(m[2]!), int.parse(m[3]!)),
      ];
  final pages = read('page');
  final juz = read('juz');
  final quarters = read('quarter');
  if (pages.length != 604) _fail('عدد الصفحات ${pages.length}');
  if (juz.length != 30) _fail('عدد الأجزاء ${juz.length}');
  if (quarters.length != 240) _fail('عدد أرباع الأحزاب ${quarters.length}');

  int key((int, int) p) => p.$1 * 1000 + p.$2;
  for (var i = 1; i < pages.length; i++) {
    if (key(pages[i]) <= key(pages[i - 1])) _fail('الصفحات غير متزايدة عند ${i + 1}');
  }
  if (key(pages.first) != 1001) _fail('الصفحة 1 لا تبدأ بالفاتحة');

  for (var i = 1; i < quarters.length; i++) {
    if (key(quarters[i]) <= key(quarters[i - 1])) _fail('أرباع الأحزاب غير متزايدة عند ${i + 1}');
  }
  if (key(quarters.first) != 1001) _fail('الربع 1 لا يبدأ بالفاتحة');
  // بداية كل جزء = بداية حزب (الربع 1 و9 و17 ...).
  for (var i = 0; i < 30; i++) {
    if (key(quarters[i * 8]) != key(juz[i])) _fail('بداية الجزء ${i + 1} لا تطابق ربع الحزب ${i * 8 + 1}');
  }

  // مقارنة مستقلة مع بيانات التطبيق: بداية الأجزاء وصفحة بداية كل سورة.
  for (var i = 0; i < 30; i++) {
    final j = kJuzStarts[i];
    if (juz[i].$1 != j.surah || juz[i].$2 != j.ayah) _fail('الجزء ${i + 1} يختلف: ${juz[i]} مقابل ${j.surah}:${j.ayah}');
  }
  int pageOf(int s, int a) {
    var p = 0;
    for (var i = 0; i < 604; i++) {
      if (key(pages[i]) <= s * 1000 + a) p = i + 1;
    }
    return p;
  }
  for (final s in kSurahs) {
    final p = pageOf(s.number, 1);
    if (p != s.startPage) _fail('صفحة بداية سورة ${s.number}: $p مقابل ${s.startPage}');
  }

  final b = StringBuffer()
    ..writeln('// مولَّد بواسطة tool/build_tafsir_and_pages.dart من بيانات Tanzil — لا يُعدَّل يدويًا.')
    ..writeln('// كل رقم = سورة×1000 + آية، وهو أول آية في الصفحة (الفهرس 0 = الصفحة 1).')
    ..writeln('const List<int> kPageStarts = [');
  for (var i = 0; i < pages.length; i += 10) {
    b.writeln('  ${pages.skip(i).take(10).map(key).join(', ')},');
  }
  b.writeln('];');
  b
    ..writeln()
    ..writeln('// بداية كل ربع حزب (240 ربعًا): الربع الأول من كل حزب = بداية الحزب، ثم الربع، النصف، ثلاثة الأرباع.')
    ..writeln('const List<int> kQuarterStarts = [');
  for (var i = 0; i < quarters.length; i += 10) {
    b.writeln('  ${quarters.skip(i).take(10).map(key).join(', ')},');
  }
  b.writeln('];');
  final thumns = _thumnStarts([for (final q in quarters) key(q)]);
  b
    ..writeln()
    ..writeln('// ثمن الربع: تقريب محسوب بنصف حروف كل ربع (ليس من بيانات مصحف مطبوع)، لأرباع فيها أكثر من آية.')
    ..writeln('const List<int> kThumnStarts = [');
  for (var i = 0; i < thumns.length; i += 10) {
    b.writeln('  ${thumns.skip(i).take(10).join(', ')},');
  }
  b.writeln('];');
  File('lib/features/quran/domain/mushaf_pages.g.dart').writeAsStringSync(b.toString());
  stdout.writeln('تم: تفسيران (6236 آية لكل)، 604 صفحة، والأجزاء وبدايات السور مطابقة لبيانات التطبيق.');
}
