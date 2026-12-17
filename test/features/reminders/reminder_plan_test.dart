import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/prayer/domain/prayer_calc.dart';
import 'package:noor_wahuda/features/reminders/domain/reminder_plan.dart';

DayTimes _day(DateTime d) => DayTimes({
  PrayerKind.fajr: DateTime(d.year, d.month, d.day, 4, 30),
  PrayerKind.sunrise: DateTime(d.year, d.month, d.day, 5, 50),
  PrayerKind.dhuhr: DateTime(d.year, d.month, d.day, 12, 10),
  PrayerKind.asr: DateTime(d.year, d.month, d.day, 15, 30),
  PrayerKind.maghrib: DateTime(d.year, d.month, d.day, 18, 5),
  PrayerKind.isha: DateTime(d.year, d.month, d.day, 19, 20),
});

void main() {
  final now = DateTime(2026, 12, 17, 10, 0);

  test('nothing enabled plans nothing', () {
    expect(
      planReminders(
        now: now,
        settings: const ReminderSettings(),
        prayerDay: _day,
        cityName: 'x',
      ),
      isEmpty,
    );
  });

  test('daily reminders skip times already passed today and cover 14 days', () {
    final plan = planReminders(
      now: now,
      settings: const ReminderSettings(
        wird: true,
        morning: true,
        evening: true,
      ),
      prayerDay: _day,
      cityName: 'الخرطوم',
    );
    // اليوم: الصباح 6:00 فات، يبقى الورد 21:00 والمساء 17:30؛ بقية الأيام الثلاثة كاملة.
    expect(plan.length, 2 + 13 * 3);
    expect(plan.first.fireAt, DateTime(2026, 12, 17, 17, 30));
    expect(plan.first.title, 'أذكار المساء');
    expect(plan.every((r) => r.fireAt.isAfter(now)), isTrue);
  });

  test('prayer reminders name the prayer and ids are unique', () {
    final plan = planReminders(
      now: now,
      settings: const ReminderSettings(prayers: true),
      prayerDay: _day,
      cityName: 'الخرطوم',
    );
    // اليوم بعد العاشرة صباحًا: الظهر والعصر والمغرب والعشاء فقط (4) + 13 يومًا × 5.
    expect(plan.length, 4 + 13 * 5);
    expect(plan.first.title, 'حان الآن وقت صلاة الظهر');
    expect(plan.first.body, contains('الخرطوم'));
    expect(plan.map((r) => r.id).toSet().length, plan.length);
    expect(plan.any((r) => r.title.contains('الشروق')), isFalse);
  });

  test('before-prayer alerts come earlier, have their own ids, work alone', () {
    final plan = planReminders(
      now: now,
      settings: const ReminderSettings(beforeMinutes: 10),
      prayerDay: _day,
      cityName: 'طرابلس',
    );
    expect(plan.length, 4 + 13 * 5);
    expect(plan.first.title, 'اقترب وقت صلاة الظهر');
    expect(plan.first.body, contains('10'));
    final both = planReminders(
      now: now,
      settings: const ReminderSettings(prayers: true, beforeMinutes: 10),
      prayerDay: _day,
      cityName: 'طرابلس',
    );
    expect(both.length, 2 * plan.length);
    expect(both.map((r) => r.id).toSet().length, both.length);
    expect(const ReminderSettings(beforeMinutes: 10).anyEnabled, isTrue);
  });

  test('settings survive a json round trip and ignore bad values', () {
    const s = ReminderSettings(
      wird: true,
      wirdMinutes: 22 * 60 + 15,
      prayers: true,
    );
    final back = ReminderSettings.fromJson(s.toJson());
    expect(back.wird, isTrue);
    expect(back.wirdMinutes, 22 * 60 + 15);
    expect(back.prayers, isTrue);
    expect(
      ReminderSettings.fromJson({'wirdMinutes': 99999}).wirdMinutes,
      const ReminderSettings().wirdMinutes,
    );
  });
}
