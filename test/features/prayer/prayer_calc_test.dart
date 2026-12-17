import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/prayer/domain/prayer_calc.dart';

void main() {
  libyaTests();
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

void libyaTests() {
  group('Libya and location helpers', () {
    test('nearest city for Tripoli and Benghazi coordinates', () {
      expect(nearestCity(32.89, 13.18).id, 'tripoli');
      expect(nearestCity(32.12, 20.07).id, 'benghazi');
      expect(approxKm(32.89, 13.18, 32.8872, 13.1913), lessThan(5));
    });

    test('time zone guess defaults', () {
      expect(cityIdFromTimeZone('Africa/Tripoli'), 'tripoli');
      expect(cityIdFromTimeZone('Mars/Base'), isNull);
      expect(cityIdFromTimeZone(null), isNull);
    });
  });
}
