// يحوّل ملف Tanzil (نسخة حرفية في tool/data) إلى assets/data/quran.json.
//
// التشغيل (من مجلد المشروع):  dart run tool/build_quran_json.dart
//
// القواعد:
//  * لا يُعدَّل أي حرف من النص. الإجراء الوحيد هو فصل البسملة المكرَّرة في أول
//    آية من كل سورة (عدا الفاتحة والتوبة): Tanzil يضعها في بداية نص الآية الأولى،
//    والتطبيق يعرضها منفصلة في رأس السورة. يُتحقَّق أن المحذوف هو نص بسملة الفاتحة نفسه.
//  * يفشل السكربت عند أي اختلاف في عدد الآيات عن بيانات السور أو العدد الكلي 6236.
import 'dart:convert';
import 'dart:io';

import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

const _source = 'tool/data/tanzil-uthmani-v1.1.txt';
const _out = 'assets/data/quran.json';

void main() {
  final lines = File(
    _source,
  ).readAsLinesSync().where((l) => RegExp(r'^\d+\|\d+\|').hasMatch(l));
  final surahs = <int, List<String>>{};
  for (final l in lines) {
    final p = l.split('|');
    final s = int.parse(p[0]);
    final a = int.parse(p[1]);
    final text = p.sublist(2).join('|');
    final list = surahs.putIfAbsent(s, () => []);
    if (a != list.length + 1) _fail('ترتيب الآيات غير متسلسل عند $s:$a');
    list.add(text);
  }

  // البسملة أربع كلمات. في سورة التين يضع Tanzil شدّة على الباء («بِّسْمِ») ضمن نصّه،
  // فتُقارن الكلمات الأربع بعد تجاهل الشدّة فقط، ويُحذف ما في المصدر كما هو.
  final basmala = surahs[1]![0];
  String bare(String t) => t.replaceAll('\u0651', '');
  var stripped = 0;
  for (var s = 2; s <= 114; s++) {
    if (s == 9) continue;
    final words = surahs[s]![0].split(' ');
    if (words.length < 5 || bare(words.take(4).join(' ')) != bare(basmala)) {
      _fail('الآية الأولى من سورة $s لا تبدأ بالبسملة');
    }
    surahs[s]![0] = words.skip(4).join(' ');
    stripped++;
  }

  if (surahs.length != 114) _fail('عدد السور ${surahs.length} بدل 114');
  var total = 0;
  for (final m in kSurahs) {
    final n = surahs[m.number]?.length ?? 0;
    if (n != m.ayahCount) _fail('سورة ${m.number}: $n آية بدل ${m.ayahCount}');
    total += n;
  }
  if (total != 6236) _fail('المجموع $total بدل 6236');

  final json = {
    'version': '1.0',
    'source':
        'Tanzil Project — Quran Text (Uthmani) v1.1 — https://tanzil.net — CC BY 3.0',
    'note':
        'النص حرفي من Tanzil؛ فُصلت البسملة المكرَّرة عن أول آية في $stripped سورة فقط.',
    'surahs': {for (final e in surahs.entries) '${e.key}': e.value},
  };
  File(
    _out,
  ).writeAsStringSync(const JsonEncoder.withIndent(null).convert(json));
  stdout.writeln(
    'تم: 114 سورة، $total آية، فُصلت البسملة في $stripped سورة → $_out',
  );
}

Never _fail(String msg) {
  stderr.writeln('فشل: $msg');
  exit(1);
}
