import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../domain/hifz.dart';

/// حالة الحفظ لكل سورة، محفوظة محليًا فقط.
class HifzController extends Notifier<Map<int, HifzEntry>> {
  static const _k = 'hifz_v1';

  /// يُستبدل في الاختبارات لتثبيت «اليوم».
  DateTime Function() clock = DateTime.now;

  @override
  Map<int, HifzEntry> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_k);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (k, v) => MapEntry(
          int.parse(k),
          HifzEntry.fromJson(v as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> setStatus(int surah, HifzStatus status) {
    final old = state[surah];
    final next = {...state};
    if (status == HifzStatus.none) {
      next.remove(surah);
    } else {
      next[surah] = HifzEntry(status, lastReview: old?.lastReview);
    }
    return _save(next);
  }

  /// تسجيل مراجعة اليوم لسورة محفوظة.
  Future<void> markReviewed(int surah) {
    final old = state[surah];
    if (old == null || old.status != HifzStatus.memorized) {
      return Future.value();
    }
    return _save({...state, surah: HifzEntry(old.status, lastReview: clock())});
  }

  Future<void> _save(Map<int, HifzEntry> next) async {
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          _k,
          jsonEncode({
            for (final e in next.entries) '${e.key}': e.value.toJson(),
          }),
        );
  }
}

final hifzProvider = NotifierProvider<HifzController, Map<int, HifzEntry>>(
  HifzController.new,
);
