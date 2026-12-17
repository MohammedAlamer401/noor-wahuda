/// منطق الحفظ والمراجعة (دون واجهة): حالة كل سورة وموعد مراجعتها.
library;

import '../../quran/domain/surah_meta.dart';

enum HifzStatus { none, learning, memorized }

/// أيام بين مراجعتين لسورة محفوظة؛ بعدها تُعدّ «مستحقة المراجعة».
const int kReviewIntervalDays = 7;

class HifzEntry {
  const HifzEntry(this.status, {this.lastReview});

  final HifzStatus status;
  final DateTime? lastReview;

  Map<String, Object?> toJson() => {
    's': status.name,
    if (lastReview != null) 'r': lastReview!.toIso8601String(),
  };

  static HifzEntry fromJson(Map<String, dynamic> j) => HifzEntry(
    HifzStatus.values.firstWhere(
      (e) => e.name == j['s'],
      orElse: () => HifzStatus.none,
    ),
    lastReview: j['r'] == null ? null : DateTime.tryParse(j['r'] as String),
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// هل السورة المحفوظة مستحقة للمراجعة اليوم؟
bool isDueForReview(HifzEntry e, DateTime now) {
  if (e.status != HifzStatus.memorized) return false;
  final last = e.lastReview;
  if (last == null) return true;
  return _day(now).difference(_day(last)).inDays >= kReviewIntervalDays;
}

/// عدد أيام التأخّر عن موعد المراجعة (0 إن لم تحن بعد، أو كانت لم تُراجَع بعد).
int overdueDays(HifzEntry e, DateTime now) {
  final last = e.lastReview;
  if (e.status != HifzStatus.memorized || last == null) return 0;
  final d = _day(now).difference(_day(last)).inDays - kReviewIntervalDays;
  return d < 0 ? 0 : d;
}

class HifzSummary {
  const HifzSummary({
    required this.memorizedSurahs,
    required this.memorizedAyahs,
    required this.learning,
    required this.due,
  });

  final int memorizedSurahs;
  final int memorizedAyahs;
  final int learning;
  final int due;

  double get fraction => memorizedAyahs / 6236;
}

HifzSummary summarize(Map<int, HifzEntry> entries, DateTime now) {
  var surahs = 0, ayahs = 0, learning = 0, due = 0;
  for (final e in entries.entries) {
    if (e.value.status == HifzStatus.memorized) {
      surahs++;
      ayahs += surahByNumber(e.key).ayahCount;
    } else if (e.value.status == HifzStatus.learning) {
      learning++;
    }
    if (isDueForReview(e.value, now)) due++;
  }
  return HifzSummary(
    memorizedSurahs: surahs,
    memorizedAyahs: ayahs,
    learning: learning,
    due: due,
  );
}
