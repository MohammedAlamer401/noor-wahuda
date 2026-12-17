import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/core/text/arabic_normalizer.dart';
import 'package:noor_wahuda/features/quran/data/quran_repository.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

/// Content-validation checks (study, section 39).
void main() {
  fullDatasetTests();
  test('114 surahs, sequential numbers, 6236 ayahs', () {
    expect(kSurahs.length, 114);
    for (var i = 0; i < 114; i++) {
      expect(kSurahs[i].number, i + 1);
      expect(kSurahs[i].name.trim(), isNotEmpty);
    }
    expect(kSurahs.fold<int>(0, (s, e) => s + e.ayahCount), 6236);
  });

  test('start pages are non-decreasing within 1..604', () {
    expect(kSurahs.first.startPage, 1);
    expect(kSurahs.last.startPage, kTotalPages);
    for (var i = 1; i < 114; i++) {
      expect(
        kSurahs[i].startPage >= kSurahs[i - 1].startPage,
        isTrue,
        reason: 'surah ${i + 1}',
      );
    }
  });

  test('medinan/meccan split matches the classification (28 medinan)', () {
    expect(kSurahs.where((s) => !s.isMeccan).length, 28);
  });

  test('30 juz starts in order, valid ayah numbers', () {
    expect(kJuzStarts.length, 30);
    for (var i = 0; i < 30; i++) {
      final j = kJuzStarts[i];
      expect(j.juz, i + 1);
      expect(j.ayah >= 1 && j.ayah <= surahByNumber(j.surah).ayahCount, isTrue);
      if (i > 0) {
        final p = kJuzStarts[i - 1];
        expect(
          j.surah > p.surah || (j.surah == p.surah && j.ayah > p.ayah),
          isTrue,
        );
      }
    }
  });

  test('sample text ayah counts match metadata', () {
    final repo = QuranRepository.sample();
    for (final s in kSurahs) {
      if (repo.hasSurah(s.number)) {
        expect(
          repo.ayahs(s.number).length,
          s.ayahCount,
          reason: 'surah ${s.number}',
        );
      }
    }
  });

  test('search ignores diacritics and alef variants', () {
    final repo = QuranRepository.sample();
    final hits = repo.search('الله احد').toList();
    expect(hits.any((a) => a.surah == 112 && a.number == 1), isTrue);
  });
}

/// يتحقق من ملف النص الكامل المضمَّن (assets/data/quran.json).
void fullDatasetTests() {
  group('full Quran dataset (assets/data/quran.json)', () {
    final json =
        jsonDecode(File('assets/data/quran.json').readAsStringSync())
            as Map<String, dynamic>;
    final surahs = (json['surahs'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(int.parse(k), List<String>.from(v as List)),
    );

    test('source and licence are recorded', () {
      expect(json['source'], allOf(contains('Tanzil'), contains('CC BY 3.0')));
    });

    test('114 surahs, per-surah ayah counts match metadata, total 6236', () {
      expect(surahs.length, 114);
      for (final m in kSurahs) {
        expect(
          surahs[m.number]!.length,
          m.ayahCount,
          reason: 'surah ${m.number}',
        );
      }
      expect(surahs.values.fold<int>(0, (a, l) => a + l.length), 6236);
    });

    test('no empty ayah, and no leaked basmala prefix after surah 1', () {
      for (final e in surahs.entries) {
        for (var i = 0; i < e.value.length; i++) {
          final t = e.value[i];
          expect(t.trim(), isNotEmpty, reason: '${e.key}:${i + 1}');
          expect(
            t,
            isNot(startsWith('بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ ')),
            reason: '${e.key}:${i + 1}',
          );
        }
      }
    });

    test(
      'well-known ayahs are intact (letter skeleton, independent of mark order)',
      () {
        String n(String t) => normalizeArabic(t);
        expect(surahs[112]!.map(n).toList(), [
          'قل هو الله احد',
          'الله الصمد',
          'لم يلد ولم يولد',
          'ولم يكن له كفوا احد',
        ]);
        expect(n(surahs[2]![0]), 'الم');
        expect(n(surahs[2]!.last), endsWith('علي القوم الكفرين'));
        expect(n(surahs[1]![0]), 'بسم الله الرحمن الرحيم');
        expect(n(surahs[114]![0]), 'قل اعوذ برب الناس');
      },
    );

    test('repository loads the same data and search works across surahs', () {
      final repo = QuranRepository.fromMap(surahs);
      expect(repo.isFullDataset, isTrue);
      expect(repo.ayahs(2).length, 286);
      expect(
        repo
            .search('الله لا اله الا هو الحي القيوم')
            .any((a) => a.surah == 2 && a.number == 255),
        isTrue,
      );
    });
  });
}
