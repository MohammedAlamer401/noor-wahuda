/// ترقيم صفحات المصحف (604 صفحة) والأجزاء، مبني على بيانات Tanzil المتحقَّق منها
/// (انظر tool/build_tafsir_and_pages.dart).
library;

import 'mushaf_pages.g.dart';
import 'surah_meta.dart';

/// موضع آية: سورة + رقم الآية.
class AyahRef {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  int get key => surah * 1000 + ayah;

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => key;

  @override
  String toString() => '$surah:$ayah';
}

/// رقم الصفحة (1..604) التي فيها الآية.
int pageOf(int surah, int ayah) {
  final key = surah * 1000 + ayah;
  var lo = 0, hi = kPageStarts.length - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) >> 1;
    if (kPageStarts[mid] <= key) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo + 1;
}

/// أول آية في الصفحة [page].
AyahRef firstAyahOfPage(int page) {
  final k = kPageStarts[page.clamp(1, kTotalPages) - 1];
  return AyahRef(k ~/ 1000, k % 1000);
}

/// كل آيات الصفحة [page] بالترتيب.
List<AyahRef> ayahsOnPage(int page) {
  final p = page.clamp(1, kTotalPages);
  final start = firstAyahOfPage(p);
  final int endKey = p == kTotalPages ? 114006 : kPageStarts[p] - 1;
  final out = <AyahRef>[];
  var s = start.surah, a = start.ayah;
  while (s * 1000 + a <= endKey) {
    out.add(AyahRef(s, a));
    if (a < surahByNumber(s).ayahCount) {
      a++;
    } else {
      s++;
      a = 1;
      if (s > 114) break;
    }
  }
  return out;
}

/// رقم الجزء (1..30) الذي فيه الآية.
int juzOf(int surah, int ayah) {
  final key = surah * 1000 + ayah;
  var juz = 1;
  for (final j in kJuzStarts) {
    if (j.surah * 1000 + j.ayah <= key) juz = j.juz;
  }
  return juz;
}

/// الجزء الذي فيه أول آية من الصفحة.
int juzOfPage(int page) {
  final a = firstAyahOfPage(page);
  return juzOf(a.surah, a.ayah);
}

/// الآية التالية في المصحف، أو null بعد آخر آية.
AyahRef? nextAyah(int surah, int ayah) {
  if (ayah < surahByNumber(surah).ayahCount) return AyahRef(surah, ayah + 1);
  if (surah < 114) return AyahRef(surah + 1, 1);
  return null;
}

/// رقم ربع الحزب (1..240) الذي تقع فيه الآية.
int quarterOf(int surah, int ayah) {
  final key = surah * 1000 + ayah;
  var lo = 0, hi = kQuarterStarts.length - 1;
  while (lo < hi) {
    final mid = (lo + hi + 1) >> 1;
    if (kQuarterStarts[mid] <= key) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  return lo + 1;
}

/// رقم الحزب (1..60) الذي فيه الآية.
int hizbOf(int surah, int ayah) => (quarterOf(surah, ayah) - 1) ~/ 4 + 1;

/// تسمية بداية ربع الحزب عند هذه الآية، أو null إن لم تكن بداية ربع.
/// الربع الأول من كل حزب يحمل «الحزب ن»، وبقيتها: ربع، نصف، ثلاثة أرباع.
String? quarterMarkAt(int surah, int ayah) {
  final key = surah * 1000 + ayah;
  final q = _quarterIndexByKey[key];
  if (q == null) return null;
  return switch (q % 4) {
    0 => 'الحزب ${(q ~/ 4) + 1}',
    1 => 'ربع الحزب',
    2 => 'نصف الحزب',
    _ => 'ثلاثة أرباع الحزب',
  };
}

/// مفتاح بداية الربع (سورة×1000+آية) ← رقمه المبدوء من 0.
final Map<int, int> _quarterIndexByKey = {
  for (var i = 0; i < kQuarterStarts.length; i++) kQuarterStarts[i]: i,
};

/// هل هذه الآية بداية حزب؟ (الربع الأول من الحزب)
bool isHizbStart(int surah, int ayah) =>
    _quarterIndexByKey[surah * 1000 + ayah]?.remainder(4) == 0;

/// علامة هامش المصحف: بداية حزب أو ربع حزب أو ثمنه.
enum MarkKind { hizb, rub, nisf, thalatha, thumn }

class MushafMark {
  const MushafMark(this.kind, {this.hizb});

  final MarkKind kind;

  /// رقم الحزب (1..60) لعلامة بداية الحزب فقط.
  final int? hizb;
}

final Set<int> _thumnKeys = kThumnStarts.toSet();

/// العلامة التي تبدأ عند هذه الآية، أو null. الأثمان تقريب محسوب (انظر kThumnStarts).
MushafMark? markAt(int surah, int ayah) {
  final key = surah * 1000 + ayah;
  final q = _quarterIndexByKey[key];
  if (q != null) {
    return switch (q % 4) {
      0 => MushafMark(MarkKind.hizb, hizb: q ~/ 4 + 1),
      1 => const MushafMark(MarkKind.rub),
      2 => const MushafMark(MarkKind.nisf),
      _ => const MushafMark(MarkKind.thalatha),
    };
  }
  if (_thumnKeys.contains(key)) return const MushafMark(MarkKind.thumn);
  return null;
}
