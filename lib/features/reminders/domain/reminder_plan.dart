import '../../prayer/domain/prayer_calc.dart';

/// تفضيلات التذكير. الأوقات بالدقائق من منتصف الليل (بتوقيت الجهاز).
class ReminderSettings {
  const ReminderSettings({
    this.wird = false,
    this.wirdMinutes = 21 * 60,
    this.morning = false,
    this.morningMinutes = 6 * 60,
    this.evening = false,
    this.eveningMinutes = 17 * 60 + 30,
    this.prayers = false,
  });

  final bool wird;
  final int wirdMinutes;
  final bool morning;
  final int morningMinutes;
  final bool evening;
  final int eveningMinutes;

  /// تنبيه عند دخول وقت كل صلاة (الفجر، الظهر، العصر، المغرب، العشاء).
  final bool prayers;

  bool get anyEnabled => wird || morning || evening || prayers;

  ReminderSettings copyWith({
    bool? wird,
    int? wirdMinutes,
    bool? morning,
    int? morningMinutes,
    bool? evening,
    int? eveningMinutes,
    bool? prayers,
  }) => ReminderSettings(
    wird: wird ?? this.wird,
    wirdMinutes: wirdMinutes ?? this.wirdMinutes,
    morning: morning ?? this.morning,
    morningMinutes: morningMinutes ?? this.morningMinutes,
    evening: evening ?? this.evening,
    eveningMinutes: eveningMinutes ?? this.eveningMinutes,
    prayers: prayers ?? this.prayers,
  );

  Map<String, Object?> toJson() => {
    'wird': wird,
    'wirdMinutes': wirdMinutes,
    'morning': morning,
    'morningMinutes': morningMinutes,
    'evening': evening,
    'eveningMinutes': eveningMinutes,
    'prayers': prayers,
  };

  factory ReminderSettings.fromJson(Map<String, Object?> j) {
    int minutes(Object? v, int fallback) =>
        v is int && v >= 0 && v < 1440 ? v : fallback;
    const d = ReminderSettings();
    return ReminderSettings(
      wird: j['wird'] == true,
      wirdMinutes: minutes(j['wirdMinutes'], d.wirdMinutes),
      morning: j['morning'] == true,
      morningMinutes: minutes(j['morningMinutes'], d.morningMinutes),
      evening: j['evening'] == true,
      eveningMinutes: minutes(j['eveningMinutes'], d.eveningMinutes),
      prayers: j['prayers'] == true,
    );
  }
}

/// تذكير مجدول: [id] فريد لكل (يوم، خانة) ليستبدل الخادم القديم ولا يكرّره.
class PlannedReminder {
  const PlannedReminder(this.id, this.fireAt, this.title, this.body);

  final int id;
  final DateTime fireAt;
  final String title;
  final String body;

  Map<String, Object?> toJson() => {
    'id': id,
    'fireAt': fireAt.toUtc().toIso8601String(),
    'title': title,
    'body': body,
  };
}

/// الصلوات التي ينبَّه إليها (بلا الشروق) مع رقم خانتها في المعرّف.
const _prayerSlots = {
  PrayerKind.fajr: 3,
  PrayerKind.dhuhr: 4,
  PrayerKind.asr: 5,
  PrayerKind.maghrib: 6,
  PrayerKind.isha: 7,
};

/// المتصفح لا يجدول إشعارًا والتطبيق مغلق، فنحسب مسبقًا تذكيرات [days] يومًا
/// ونرسلها للخادم؛ تُجدَّد تلقائيًا عند كل فتح للتطبيق.
List<PlannedReminder> planReminders({
  required DateTime now,
  required ReminderSettings settings,
  required DayTimes Function(DateTime day) prayerDay,
  required String cityName,
  int days = 14,
}) {
  final out = <PlannedReminder>[];
  final horizon = now.add(const Duration(seconds: 20));
  for (var i = 0; i < days; i++) {
    final day = DateTime(now.year, now.month, now.day + i);
    final key = day.year * 10000 + day.month * 100 + day.day;
    void add(int slot, DateTime at, String title, String body) {
      if (at.isAfter(horizon)) {
        out.add(PlannedReminder(key * 10 + slot, at, title, body));
      }
    }

    DateTime at(int minutes) =>
        DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

    if (settings.wird) {
      add(
        0,
        at(settings.wirdMinutes),
        'وردك اليومي',
        'حان وقت وردك من القرآن — ولو صفحة واحدة.',
      );
    }
    if (settings.morning) {
      add(
        1,
        at(settings.morningMinutes),
        'أذكار الصباح',
        'ابدأ يومك بذكر الله.',
      );
    }
    if (settings.evening) {
      add(
        2,
        at(settings.eveningMinutes),
        'أذكار المساء',
        'اختم يومك بذكر الله.',
      );
    }
    if (settings.prayers) {
      final times = prayerDay(day).times;
      for (final e in _prayerSlots.entries) {
        final t = times[e.key];
        if (t != null) {
          add(
            e.value,
            t,
            'حان الآن وقت صلاة ${prayerName(e.key)}',
            'بحسب توقيت $cityName',
          );
        }
      }
    }
  }
  out.sort((a, b) => a.fireAt.compareTo(b.fireAt));
  return out.length > 400 ? out.sublist(0, 400) : out;
}
