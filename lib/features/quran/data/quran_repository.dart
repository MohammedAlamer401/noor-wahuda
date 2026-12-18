/// Local-first Quran text source.
///
/// The authoritative text must come from a verified dataset
/// (`assets/data/quran.json`, see assets/data/README.md). Until that file is
/// added, only a tiny built-in sample of short surahs is available, and the
/// UI tells the user clearly that the rest of the text is not added yet.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/text/arabic_normalizer.dart';

class Ayah {
  const Ayah(this.surah, this.number, this.text);
  final int surah;
  final int number;
  final String text;
}

Map<int, List<String>> _parseSurahs(String raw) {
  final json = jsonDecode(raw) as Map<String, dynamic>;
  return (json['surahs'] as Map<String, dynamic>).map(
    (k, v) => MapEntry(int.parse(k), List<String>.from(v as List)),
  );
}

class QuranRepository {
  QuranRepository._(this._surahs, this.isFullDataset);

  final Map<int, List<String>> _surahs;

  /// True when the verified full dataset was loaded from assets.
  final bool isFullDataset;

  /// Loads `assets/data/quran.json` if present, otherwise the built-in sample.
  static Future<QuranRepository> load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/quran.json');
      // فكّ JSON (1.3MB) في isolate منفصل كي لا يتجمّد خيط الواجهة عند الإقلاع.
      final surahs = await compute(_parseSurahs, raw);
      return QuranRepository._(surahs, true);
    } catch (_) {
      return QuranRepository._(_sample, false);
    }
  }

  /// For tests: a full dataset built from an already-parsed map.
  factory QuranRepository.fromMap(Map<int, List<String>> surahs) =>
      QuranRepository._(surahs, true);

  /// For tests.
  factory QuranRepository.sample() => QuranRepository._(_sample, false);

  bool hasSurah(int number) => _surahs.containsKey(number);

  /// نص آية واحدة، أو null إن لم يكن موجودًا.
  String? text(int surah, int ayah) {
    final list = _surahs[surah];
    if (list == null || ayah < 1 || ayah > list.length) return null;
    return list[ayah - 1];
  }

  List<Ayah> ayahs(int surah) {
    final list = _surahs[surah];
    if (list == null) return const [];
    return [for (var i = 0; i < list.length; i++) Ayah(surah, i + 1, list[i])];
  }

  /// All ayahs whose text contains [query] (compared after Arabic normalization).
  Iterable<Ayah> search(String query) sync* {
    final q = normalizeArabic(query);
    if (q.isEmpty) return;
    for (final entry in _surahs.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        if (normalizeArabic(entry.value[i]).contains(q)) {
          yield Ayah(entry.key, i + 1, entry.value[i]);
        }
      }
    }
  }
}

/// Loaded once in `main()` and injected (local-first: nothing waits on the network).
final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => throw UnimplementedError(
    'quranRepositoryProvider must be overridden in main()',
  ),
);

/// Built-in sample (short surahs). Ayah 1 of Al-Fatiha is the basmala,
/// as in the Hafs count; for other surahs the basmala is shown as a header.
const Map<int, List<String>> _sample = {
  1: [
    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
    'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
    'الرَّحْمَٰنِ الرَّحِيمِ',
    'مَالِكِ يَوْمِ الدِّينِ',
    'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
    'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
    'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
  ],
  103: [
    'وَالْعَصْرِ',
    'إِنَّ الْإِنسَانَ لَفِي خُسْرٍ',
    'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
  ],
  108: [
    'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
    'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
    'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
  ],
  110: [
    'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
    'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
    'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
  ],
  112: [
    'قُلْ هُوَ اللَّهُ أَحَدٌ',
    'اللَّهُ الصَّمَدُ',
    'لَمْ يَلِدْ وَلَمْ يُولَدْ',
    'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
  ],
  113: [
    'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
    'مِن شَرِّ مَا خَلَقَ',
    'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
    'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
    'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
  ],
  114: [
    'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
    'مَلِكِ النَّاسِ',
    'إِلَٰهِ النَّاسِ',
    'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
    'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
    'مِنَ الْجِنَّةِ وَالنَّاسِ',
  ],
};
