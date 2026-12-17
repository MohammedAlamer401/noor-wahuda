import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Reciter {
  const Reciter(this.id, this.name, this.style, {this.readId, this.folderUrl});

  final String id;
  final String name;
  final String style;

  /// قارئ أضافه المستخدم من mp3quran.net: رقم القراءة ومجلد ملفات السور.
  /// القرّاء المضمَّنون لا يحملونهما ويكون توقيتهم في ملف داخل التطبيق.
  final int? readId;
  final String? folderUrl;

  bool get isCustom => readId != null;

  /// توقيت الآيات لهذا القارئ (مولَّد بـ tool/build_audio_timings.py).
  String get timingsAsset => 'assets/data/audio/$id.json';

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'style': style,
    'read': readId,
    'folder': folderUrl,
  };

  static Reciter? fromJson(Object? j) {
    if (j is! Map) return null;
    final id = j['id'],
        name = j['name'],
        read = j['read'],
        folder = j['folder'];
    if (id is! String || name is! String || read is! int || folder is! String) {
      return null;
    }
    if (!folder.startsWith('https://')) return null;
    return Reciter(
      id,
      name,
      (j['style'] as String?) ?? 'مرتّل',
      readId: read,
      folderUrl: folder,
    );
  }
}

/// القرّاء المتاحون؛ كلهم برواية حفص عن عاصم. التلاوة ملف واحد لكل سورة
/// من quranicaudio.com مع توقيت بداية كل آية من Quran.com (مضمَّن في التطبيق).
const List<Reciter> kReciters = [
  Reciter('husary', 'الشيخ محمود خليل الحصري', 'مرتّل'),
  Reciter('minshawi', 'الشيخ محمد صديق المنشاوي', 'مرتّل'),
  Reciter('afasy', 'الشيخ مشاري راشد العفاسي', 'مرتّل'),
  Reciter('basit', 'الشيخ عبد الباسط عبد الصمد', 'مرتّل'),
  Reciter('sudais', 'الشيخ عبد الرحمن السديس', 'مرتّل'),
  Reciter('shuraym', 'الشيخ سعود الشريم', 'مرتّل'),
  Reciter('shatri', 'الشيخ أبو بكر الشاطري', 'مرتّل'),
  Reciter('maher', 'الشيخ ماهر المعيقلي', 'مرتّل'),
];

Reciter reciterById(String id) =>
    kReciters.firstWhere((r) => r.id == id, orElse: () => kReciters.first);

/// تلاوة سورة كاملة: رابط الملف وبداية كل آية بالميلي ثانية.
class SurahAudio {
  const SurahAudio(this.url, this.starts, this.endMs);

  final String url;

  /// بداية كل آية (الطول = عدد الآيات).
  final List<int> starts;
  final int endMs;

  int get ayahCount => starts.length;

  /// موضع بداية الآية [ayah] (يبدأ العدّ من 1).
  Duration startOf(int ayah) =>
      Duration(milliseconds: starts[(ayah - 1).clamp(0, starts.length - 1)]);

  /// الآية التي تُتلى عند الموضع [ms] (1-based).
  int ayahAt(int ms) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (starts[mid] <= ms) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }
}

class ReciterTimings {
  ReciterTimings._(this._template, this._surahs);

  factory ReciterTimings.parse(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final surahs = <int, List<int>>{
      for (final e in (json['surahs'] as Map<String, dynamic>).entries)
        int.parse(e.key): [for (final v in e.value as List<dynamic>) v as int],
    };
    return ReciterTimings._(json['url'] as String, surahs);
  }

  final String _template;
  final Map<int, List<int>> _surahs;

  SurahAudio surah(int n) {
    final all = _surahs[n]!;
    final url = _template
        .replaceFirst('{nnn}', n.toString().padLeft(3, '0'))
        .replaceFirst('{n}', '$n');
    return SurahAudio(url, all.sublist(0, all.length - 1), all.last);
  }
}

/// تلاوة سورة لقارئ أضافه المستخدم: التوقيت من واجهة mp3quran.net عند الطلب.
Future<SurahAudio> fetchMp3QuranAudio(
  http.Client client,
  Reciter r,
  int surah,
) async {
  final res = await client
      .get(
        Uri.parse(
          'https://mp3quran.net/api/v3/ayat_timing?surah=$surah&read=${r.readId}',
        ),
      )
      .timeout(const Duration(seconds: 20));
  if (res.statusCode != 200) throw StateError('timing ${res.statusCode}');
  final rows = [
    for (final e in jsonDecode(res.body) as List<dynamic>)
      if ((e as Map<String, dynamic>)['ayah'] as int >= 1) e,
  ]..sort((a, b) => (a['ayah'] as int).compareTo(b['ayah'] as int));
  if (rows.isEmpty) throw StateError('no timings');
  final starts = [for (final e in rows) e['start_time'] as int];
  starts[0] = 0;
  return SurahAudio(
    '${r.folderUrl}${surah.toString().padLeft(3, '0')}.mp3',
    starts,
    rows.last['end_time'] as int,
  );
}

final reciterTimingsProvider = FutureProvider.family<ReciterTimings, String>((
  ref,
  id,
) async {
  return ReciterTimings.parse(
    await rootBundle.loadString(reciterById(id).timingsAsset),
  );
});
