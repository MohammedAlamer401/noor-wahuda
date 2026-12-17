import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/core/text/arabic_normalizer.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';
import 'package:noor_wahuda/features/tafsir/data/tafsir_repository.dart';

void main() {
  for (final src in kTafsirSources) {
    test('${src.id}: 114 surahs, every ayah has non-empty tafsir', () {
      final book = TafsirBook.parse(
        File('assets/data/tafsir_${src.id}.json').readAsStringSync(),
      );
      var total = 0;
      for (final s in kSurahs) {
        for (var a = 1; a <= s.ayahCount; a++) {
          final t = book.text(s.number, a);
          expect(t, isNotNull, reason: '${s.number}:$a');
          expect(t!.trim(), isNotEmpty, reason: '${s.number}:$a');
          total++;
        }
        expect(book.text(s.number, s.ayahCount + 1), isNull);
      }
      expect(total, 6236);
    });
  }

  test('muyassar content and search', () {
    final book = TafsirBook.parse(
      File('assets/data/tafsir_muyassar.json').readAsStringSync(),
    );
    expect(
      normalizeArabic(book.text(1, 2)!),
      contains('الحمد لله رب العالمين'),
    );
    final hits = book.search('الكرسي');
    expect(hits.any((h) => h.surah == 2 && h.ayah == 255), isTrue);
    expect(book.search(''), isEmpty);
  });
}
