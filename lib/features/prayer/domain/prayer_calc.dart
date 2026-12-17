/// مواقيت الصلاة تُحسب على الجهاز بالكامل (بدون إنترنت ولا إذن موقع) من إحداثيات
/// مدينة يختارها المستخدم، بمكتبة adhan (حسابات فلكية).
library;

import 'package:adhan/adhan.dart';

class City {
  const City(this.id, this.name, this.country, this.lat, this.lng, this.method);

  final String id;
  final String name;
  final String country;
  final double lat;
  final double lng;

  /// الطريقة الأنسب افتراضيًا لبلد المدينة.
  final CalculationMethod method;
}

const List<City> kCities = [
  City(
    'khartoum',
    'الخرطوم',
    'السودان',
    15.5007,
    32.5599,
    CalculationMethod.egyptian,
  ),
  City(
    'portsudan',
    'بورتسودان',
    'السودان',
    19.6158,
    37.2164,
    CalculationMethod.egyptian,
  ),
  City('cairo', 'القاهرة', 'مصر', 30.0444, 31.2357, CalculationMethod.egyptian),
  City(
    'alex',
    'الإسكندرية',
    'مصر',
    31.2001,
    29.9187,
    CalculationMethod.egyptian,
  ),
  City(
    'makkah',
    'مكة المكرمة',
    'السعودية',
    21.3891,
    39.8579,
    CalculationMethod.umm_al_qura,
  ),
  City(
    'madinah',
    'المدينة المنورة',
    'السعودية',
    24.5247,
    39.5692,
    CalculationMethod.umm_al_qura,
  ),
  City(
    'riyadh',
    'الرياض',
    'السعودية',
    24.7136,
    46.6753,
    CalculationMethod.umm_al_qura,
  ),
  City(
    'jeddah',
    'جدة',
    'السعودية',
    21.4858,
    39.1925,
    CalculationMethod.umm_al_qura,
  ),
  City('dubai', 'دبي', 'الإمارات', 25.2048, 55.2708, CalculationMethod.dubai),
  City(
    'doha',
    'الدوحة',
    'قطر',
    25.2854,
    51.5310,
    CalculationMethod.umm_al_qura,
  ),
  City(
    'kuwait',
    'الكويت',
    'الكويت',
    29.3759,
    47.9774,
    CalculationMethod.kuwait,
  ),
  City(
    'muscat',
    'مسقط',
    'عُمان',
    23.5880,
    58.3829,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'sanaa',
    'صنعاء',
    'اليمن',
    15.3694,
    44.1910,
    CalculationMethod.umm_al_qura,
  ),
  City(
    'amman',
    'عمّان',
    'الأردن',
    31.9454,
    35.9284,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'jerusalem',
    'القدس',
    'فلسطين',
    31.7683,
    35.2137,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'beirut',
    'بيروت',
    'لبنان',
    33.8938,
    35.5018,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'damascus',
    'دمشق',
    'سوريا',
    33.5138,
    36.2765,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'baghdad',
    'بغداد',
    'العراق',
    33.3152,
    44.3661,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'tripoli',
    'طرابلس',
    'ليبيا',
    32.8872,
    13.1913,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'tunis',
    'تونس',
    'تونس',
    36.8065,
    10.1815,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'algiers',
    'الجزائر',
    'الجزائر',
    36.7538,
    3.0588,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'rabat',
    'الرباط',
    'المغرب',
    34.0209,
    -6.8416,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'istanbul',
    'إسطنبول',
    'تركيا',
    41.0082,
    28.9784,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'london',
    'لندن',
    'بريطانيا',
    51.5072,
    -0.1276,
    CalculationMethod.muslim_world_league,
  ),
];

City cityById(String id) =>
    kCities.firstWhere((c) => c.id == id, orElse: () => kCities.first);

const Map<CalculationMethod, String> kMethodNames = {
  CalculationMethod.egyptian: 'الهيئة المصرية العامة للمساحة',
  CalculationMethod.umm_al_qura: 'أم القرى (السعودية)',
  CalculationMethod.muslim_world_league: 'رابطة العالم الإسلامي',
  CalculationMethod.dubai: 'دبي',
  CalculationMethod.kuwait: 'الكويت',
  CalculationMethod.karachi: 'جامعة العلوم الإسلامية — كراتشي',
};

enum PrayerKind { fajr, sunrise, dhuhr, asr, maghrib, isha }

String prayerName(PrayerKind k) => switch (k) {
  PrayerKind.fajr => 'الفجر',
  PrayerKind.sunrise => 'الشروق',
  PrayerKind.dhuhr => 'الظهر',
  PrayerKind.asr => 'العصر',
  PrayerKind.maghrib => 'المغرب',
  PrayerKind.isha => 'العشاء',
};

class DayTimes {
  const DayTimes(this.times);

  final Map<PrayerKind, DateTime> times;

  /// أول وقت بعد [now] اليوم، أو null إن انتهت صلوات اليوم.
  MapEntry<PrayerKind, DateTime>? next(DateTime now) {
    for (final e in times.entries) {
      if (e.value.isAfter(now)) return e;
    }
    return null;
  }
}

/// أوقات يوم [date] في [city] بالطريقة [method]، بتوقيت الجهاز أو بإزاحة [utcOffset].
DayTimes calculate(
  City city,
  CalculationMethod method,
  DateTime date, {
  Duration? utcOffset,
}) {
  final params = method.getParameters();
  final t = PrayerTimes(
    Coordinates(city.lat, city.lng),
    DateComponents(date.year, date.month, date.day),
    params,
    utcOffset: utcOffset,
  );
  DateTime l(DateTime d) => utcOffset == null ? d.toLocal() : d;
  return DayTimes({
    PrayerKind.fajr: l(t.fajr),
    PrayerKind.sunrise: l(t.sunrise),
    PrayerKind.dhuhr: l(t.dhuhr),
    PrayerKind.asr: l(t.asr),
    PrayerKind.maghrib: l(t.maghrib),
    PrayerKind.isha: l(t.isha),
  });
}

/// اتجاه القبلة بالدرجات من الشمال الحقيقي مع عقارب الساعة.
double qiblaDegrees(City city) =>
    Qibla(Coordinates(city.lat, city.lng)).direction;
