// يحوّل ملف الأذكار المأخوذ من «حصن المسلم» (سعيد بن علي بن وهف القحطاني)
// إلى assets/data/adhkar.json بدون الصوتيات.
//
// المصدر: https://github.com/rn0x/Adhkar-json (نص حرفي محفوظ في tool/data/adhkar-hisn-source.json).
// التشغيل:  dart run tool/build_adhkar_json.dart
import 'dart:convert';
import 'dart:io';

Never _fail(String m) {
  stderr.writeln('فشل: $m');
  exit(1);
}

void main() {
  final src = jsonDecode(File('tool/data/adhkar-hisn-source.json').readAsStringSync()) as List;
  final cats = <Map<String, Object>>[];
  var items = 0;
  for (final c in src.cast<Map<String, dynamic>>()) {
    final name = (c['category'] as String).trim();
    final list = <Map<String, Object>>[];
    for (final i in (c['array'] as List).cast<Map<String, dynamic>>()) {
      final text = (i['text'] as String).trim();
      final count = i['count'] as int;
      if (text.isEmpty) _fail('نص فارغ في «$name»');
      if (count < 1 || count > 1000) _fail('عدد غير منطقي ($count) في «$name»');
      list.add({'id': i['id'] as int, 'text': text, 'count': count});
    }
    if (list.isEmpty) _fail('فئة فارغة: $name');
    cats.add({'id': c['id'] as int, 'name': name, 'items': list});
    items += list.length;
  }
  final ids = cats.map((c) => c['id']).toSet();
  if (ids.length != cats.length) _fail('أرقام الفئات مكرَّرة');
  final json = {
    'version': '1.0',
    'source': 'حصن المسلم — سعيد بن علي بن وهف القحطاني (النص عبر https://github.com/rn0x/Adhkar-json، بدون الصوتيات)',
    'categories': cats,
  };
  File('assets/data/adhkar.json').writeAsStringSync(const JsonEncoder.withIndent(null).convert(json));
  stdout.writeln('تم: ${cats.length} فئة، $items ذكرًا.');
}
