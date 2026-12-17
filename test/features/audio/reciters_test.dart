import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/audio/data/reciters.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';

void main() {
  test('reciter ids are unique and unknown id falls back', () {
    expect(kReciters.map((r) => r.id).toSet().length, kReciters.length);
    expect(reciterById('nobody').id, kReciters.first.id);
  });

  test('every reciter has timings for all 114 surahs matching ayah counts', () {
    for (final r in kReciters) {
      final t = ReciterTimings.parse(File(r.timingsAsset).readAsStringSync());
      for (var s = 1; s <= 114; s++) {
        final a = t.surah(s);
        expect(
          a.ayahCount,
          surahByNumber(s).ayahCount,
          reason: '${r.id} surah $s',
        );
        expect(a.starts.first, 0);
        expect(
          a.url,
          matches(
            RegExp(
              r'^https://(download\.quranicaudio\.com|cdn\.mp3quran\.net)/',
            ),
          ),
        );
        expect(a.url, endsWith('.mp3'));
        expect(a.url, isNot(contains('{')));
      }
    }
  });

  test('ayahAt maps a position to the ayah being recited', () {
    const a = SurahAudio('u', [0, 6000, 11000, 16000], 20000);
    expect(a.ayahAt(0), 1);
    expect(a.ayahAt(5999), 1);
    expect(a.ayahAt(6000), 2);
    expect(a.ayahAt(15999), 3);
    expect(a.ayahAt(19999), 4);
    expect(a.startOf(3), const Duration(milliseconds: 11000));
  });

  test('padded and plain URL templates resolve', () {
    final t = ReciterTimings.parse(
      '{"url":"https://x/y/{nnn}.mp3","surahs":{"1":[0,5,9]}}',
    );
    expect(t.surah(1).url, 'https://x/y/001.mp3');
    final u = ReciterTimings.parse(
      '{"url":"https://x/y/{n}.mp3","surahs":{"1":[0,5,9]}}',
    );
    expect(u.surah(1).url, 'https://x/y/1.mp3');
  });
}
