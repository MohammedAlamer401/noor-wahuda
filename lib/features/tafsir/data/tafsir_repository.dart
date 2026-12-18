/// كتب التفسير المضمَّنة (نص حرفي من مشروع Tanzil، انظر tool/build_tafsir_and_pages.dart).
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/text/arabic_normalizer.dart';

class TafsirSource {
  const TafsirSource(this.id, this.name, this.author);

  final String id;
  final String name;
  final String author;
}

const List<TafsirSource> kTafsirSources = [
  TafsirSource(
    'muyassar',
    'التفسير الميسر',
    'مجمع الملك فهد لطباعة المصحف الشريف',
  ),
  TafsirSource(
    'jalalayn',
    'تفسير الجلالين',
    'جلال الدين المحلي وجلال الدين السيوطي',
  ),
];

TafsirSource tafsirSourceById(String id) => kTafsirSources.firstWhere(
  (s) => s.id == id,
  orElse: () => kTafsirSources.first,
);

class TafsirHit {
  const TafsirHit(this.surah, this.ayah, this.text);

  final int surah;
  final int ayah;
  final String text;
}

class TafsirBook {
  TafsirBook(this._surahs);

  final Map<int, List<String>> _surahs;
  List<(int, int, String)>? _normalized;

  static TafsirBook parse(String raw) => TafsirBook(_parseSurahs(raw));

  /// نفس [parse] لكن في isolate منفصل (ملفات التفسير 2–2.5MB).
  static Future<TafsirBook> parseAsync(String raw) async =>
      TafsirBook(await compute(_parseSurahs, raw));

  static Map<int, List<String>> _parseSurahs(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['surahs'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(int.parse(k), List<String>.from(v as List)),
    );
  }

  String? text(int surah, int ayah) {
    final list = _surahs[surah];
    if (list == null || ayah < 1 || ayah > list.length) return null;
    return list[ayah - 1];
  }

  /// نتائج البحث (بعد تطبيع العربية)، بحد أقصى [limit].
  List<TafsirHit> search(String query, {int limit = 50}) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return const [];
    final norm = _normalized ??= [
      for (final e in _surahs.entries)
        for (var i = 0; i < e.value.length; i++)
          (e.key, i + 1, normalizeArabic(e.value[i])),
    ];
    final out = <TafsirHit>[];
    for (final (s, a, n) in norm) {
      if (n.contains(q)) {
        out.add(TafsirHit(s, a, _surahs[s]![a - 1]));
        if (out.length >= limit) break;
      }
    }
    return out;
  }
}

/// يُحمَّل الكتاب عند أول طلب فقط.
final tafsirBookProvider = FutureProvider.family<TafsirBook, String>((
  ref,
  id,
) async {
  final raw = await rootBundle.loadString('assets/data/tafsir_$id.json');
  return TafsirBook.parseAsync(raw);
});
