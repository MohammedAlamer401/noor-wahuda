import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/prayer/domain/prayer_calc.dart';

void main() {
  test('Makkah mid-summer times are in the expected windows (UTC+3)', () {
    final d = calculate(
      cityById('makkah'),
      CalculationMethod.umm_al_qura,
      DateTime(2026, 6, 21),
      utcOffset: const Duration(hours: 3),
    );
    final t = d.times;
    expect(t[PrayerKind.fajr]!.hour, 4);
    expect(t[PrayerKind.sunrise]!.hour, anyOf(5, 6));
    expect(t[PrayerKind.dhuhr]!.hour, 12);
    expect(t[PrayerKind.asr]!.hour, anyOf(15, 16));
    expect(t[PrayerKind.maghrib]!.hour, 19);
    expect(t[PrayerKind.isha]!.hour, 20);
  });

  test('times are strictly increasing and next prayer works', () {
    final d = calculate(
      cityById('khartoum'),
      CalculationMethod.egyptian,
      DateTime(2026, 3, 10),
      utcOffset: const Duration(hours: 2),
    );
    final list = d.times.values.toList();
    for (var i = 1; i < list.length; i++) {
      expect(list[i].isAfter(list[i - 1]), isTrue);
    }
    expect(d.next(list[1])!.key, PrayerKind.dhuhr);
    expect(d.next(list.last), isNull);
  });

  test('qibla direction', () {
    expect(qiblaDegrees(cityById('cairo')), inInclusiveRange(133, 138));
    expect(qiblaDegrees(cityById('khartoum')), inInclusiveRange(45, 52));
  });
}
