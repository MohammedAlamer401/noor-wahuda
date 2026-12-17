/// مواقيت الصلاة تُحسب على الجهاز بالكامل (بدون إنترنت ولا إذن موقع) من إحداثيات
/// مدينة يختارها المستخدم، بمكتبة adhan (حسابات فلكية).
library;

import 'dart:math';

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
    'benghazi',
    'بنغازي',
    'ليبيا',
    32.1167,
    20.0667,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'misrata',
    'مصراتة',
    'ليبيا',
    32.3754,
    15.0925,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'zawiya',
    'الزاوية',
    'ليبيا',
    32.7571,
    12.7276,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'zliten',
    'زليتن',
    'ليبيا',
    32.4674,
    14.5687,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'khoms',
    'الخمس',
    'ليبيا',
    32.6486,
    14.2619,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'sirte',
    'سرت',
    'ليبيا',
    31.2089,
    16.5887,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'ajdabiya',
    'أجدابيا',
    'ليبيا',
    30.7554,
    20.2263,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'bayda',
    'البيضاء',
    'ليبيا',
    32.7627,
    21.7551,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'derna',
    'درنة',
    'ليبيا',
    32.767,
    22.6367,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'tobruk',
    'طبرق',
    'ليبيا',
    32.0836,
    23.9764,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'sabha',
    'سبها',
    'ليبيا',
    27.0377,
    14.4283,
    CalculationMethod.muslim_world_league,
  ),
  City(
    'gharyan',
    'غريان',
    'ليبيا',
    32.1722,
    13.0203,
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

/// المدينة المعروفة الأقرب إلى الإحداثيات.
City nearestCity(double lat, double lng) {
  City best = kCities.first;
  var bestD = double.infinity;
  for (final c in kCities) {
    final dLat = c.lat - lat, dLng = (c.lng - lng) * 0.85;
    final d = dLat * dLat + dLng * dLng;
    if (d < bestD) {
      bestD = d;
      best = c;
    }
  }
  return best;
}

/// بُعد تقريبي بالكيلومتر بين نقطتين (كافٍ لاختيار «أقرب مدينة»).
double approxKm(double lat1, double lng1, double lat2, double lng2) {
  final dLat = (lat1 - lat2) * 111.0;
  final dLng = (lng1 - lng2) * 111.0 * 0.85;
  return sqrt(dLat * dLat + dLng * dLng);
}

/// تخمين المدينة من المنطقة الزمنية للجهاز (بلا إذن موقع)؛ null إن لم تُعرف.
String? cityIdFromTimeZone(String? tz) => const {
  'Africa/Tripoli': 'tripoli',
  'Africa/Khartoum': 'khartoum',
  'Africa/Cairo': 'cairo',
  'Asia/Riyadh': 'riyadh',
  'Asia/Dubai': 'dubai',
  'Asia/Qatar': 'doha',
  'Asia/Kuwait': 'kuwait',
  'Asia/Muscat': 'muscat',
  'Asia/Aden': 'sanaa',
  'Asia/Amman': 'amman',
  'Asia/Beirut': 'beirut',
  'Asia/Damascus': 'damascus',
  'Asia/Baghdad': 'baghdad',
  'Africa/Tunis': 'tunis',
  'Africa/Algiers': 'algiers',
  'Africa/Casablanca': 'rabat',
  'Europe/Istanbul': 'istanbul',
  'Europe/London': 'london',
}[tz];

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
