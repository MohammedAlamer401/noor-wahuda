import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/text/arabic_normalizer.dart';

class Dhikr {
  const Dhikr({required this.id, required this.text, required this.count});

  final int id;
  final String text;

  /// عدد التكرار المطلوب.
  final int count;
}

class DhikrCategory {
  const DhikrCategory({
    required this.id,
    required this.name,
    required this.items,
  });

  final int id;
  final String name;
  final List<Dhikr> items;

  /// مفتاح عدّاد الذكر داخل الفئة (يُخزَّن يوميًا).
  String counterKey(Dhikr d) => '$id:${d.id}';
}

class AdhkarRepository {
  AdhkarRepository(this.categories);

  final List<DhikrCategory> categories;

  static AdhkarRepository parse(String raw) {
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return AdhkarRepository([
      for (final c in (json['categories'] as List).cast<Map<String, dynamic>>())
        DhikrCategory(
          id: c['id'] as int,
          name: c['name'] as String,
          items: [
            for (final i in (c['items'] as List).cast<Map<String, dynamic>>())
              Dhikr(
                id: i['id'] as int,
                text: i['text'] as String,
                count: i['count'] as int,
              ),
          ],
        ),
    ]);
  }

  static Future<AdhkarRepository> load() async =>
      parse(await rootBundle.loadString('assets/data/adhkar.json'));

  DhikrCategory? byId(int id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// فئات يطابق اسمها [query] (بعد تطبيع العربية).
  List<DhikrCategory> search(String query) {
    final q = normalizeArabic(query);
    if (q.isEmpty) return categories;
    return [
      for (final c in categories)
        if (normalizeArabic(c.name).contains(q)) c,
    ];
  }
}

final adhkarRepositoryProvider = FutureProvider<AdhkarRepository>(
  (ref) => AdhkarRepository.load(),
);
