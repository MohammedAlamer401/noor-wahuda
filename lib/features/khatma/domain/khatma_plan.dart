import '../../quran/domain/surah_meta.dart';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// A khatma (full-reading) plan: pure logic, no Flutter or storage deps,
/// so it is fully unit-testable (study section 38).
class KhatmaPlan {
  const KhatmaPlan({
    required this.days,
    required this.start,
    this.pagesRead = 0,
    this.todayPages = 0,
    required this.todayDate,
  });

  factory KhatmaPlan.create({required int days, required DateTime now}) =>
      KhatmaPlan(days: days, start: _dateOnly(now), todayDate: _dateOnly(now));

  /// Planned length of the khatma in days (>= 1).
  final int days;
  final DateTime start;

  /// Total pages read since [start].
  final int pagesRead;

  /// Pages read on [todayDate] (rolls over when the day changes).
  final int todayPages;
  final DateTime todayDate;

  /// Pages per day if the plan is followed evenly.
  int get dailyPages => (kTotalPages / days).ceil();

  double get progress => (pagesRead / kTotalPages).clamp(0.0, 1.0);

  int get remainingPages => (kTotalPages - pagesRead).clamp(0, kTotalPages);

  bool get isComplete => pagesRead >= kTotalPages;

  /// 1-based day number of the plan for [now].
  int dayNumber(DateTime now) => _dateOnly(now).difference(start).inDays + 1;

  /// Days left including today (never below 1).
  int daysLeft(DateTime now) {
    final left = days - dayNumber(now) + 1;
    return left < 1 ? 1 : left;
  }

  /// Pages read today as of [now] (0 if the stored day is stale).
  int pagesToday(DateTime now) => _dateOnly(now) == todayDate ? todayPages : 0;

  /// Today's target, re-balanced so a missed day spreads over the days left.
  int targetToday(DateTime now) {
    final beforeToday = pagesRead - pagesToday(now);
    final remaining = kTotalPages - beforeToday;
    if (remaining <= 0) return 0;
    return (remaining / daysLeft(now)).ceil();
  }

  int remainingToday(DateTime now) {
    final r = targetToday(now) - pagesToday(now);
    return r < 0 ? 0 : r;
  }

  /// Whether we are behind the even schedule.
  bool isBehind(DateTime now) {
    final expected = (dayNumber(now) - 1) * dailyPages;
    return pagesRead - pagesToday(now) < expected;
  }

  KhatmaPlan addPages(int n, DateTime now) {
    final today = _dateOnly(now);
    final base = today == todayDate ? todayPages : 0;
    final newToday = (base + n).clamp(0, kTotalPages);
    final delta = newToday - base;
    return KhatmaPlan(
      days: days,
      start: start,
      pagesRead: (pagesRead + delta).clamp(0, kTotalPages),
      todayPages: newToday,
      todayDate: today,
    );
  }

  Map<String, Object> toMap() => {
    'days': days,
    'start': start.toIso8601String(),
    'pagesRead': pagesRead,
    'todayPages': todayPages,
    'todayDate': todayDate.toIso8601String(),
  };

  static KhatmaPlan? fromMap(Map<String, dynamic>? m) {
    if (m == null) return null;
    try {
      return KhatmaPlan(
        days: m['days'] as int,
        start: DateTime.parse(m['start'] as String),
        pagesRead: m['pagesRead'] as int,
        todayPages: m['todayPages'] as int,
        todayDate: DateTime.parse(m['todayDate'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}
