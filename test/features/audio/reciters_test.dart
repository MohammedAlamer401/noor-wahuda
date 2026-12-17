import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/audio/data/reciters.dart';

void main() {
  test('ayah URLs follow the EveryAyah pattern', () {
    expect(reciterById('husary').ayahUrl(2, 255), 'https://everyayah.com/data/Husary_128kbps/002255.mp3');
    expect(reciterById('afasy').ayahUrl(114, 6), 'https://everyayah.com/data/Alafasy_128kbps/114006.mp3');
  });

  test('reciter ids are unique and unknown id falls back', () {
    expect(kReciters.map((r) => r.id).toSet().length, kReciters.length);
    expect(reciterById('nope').id, kReciters.first.id);
  });
}
