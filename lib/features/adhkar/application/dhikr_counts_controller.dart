import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

/// عدّادات الأذكار؛ تُصفَّر تلقائياً مع بداية كل يوم.
class DhikrCountsController extends Notifier<Map<String, int>> {
  static const _kDay = 'dhikr_day';
  static const _kCounts = 'dhikr_counts';

  /// يُستبدل في الاختبارات لتثبيت «اليوم».
  DateTime Function() clock = DateTime.now;

  @override
  Map<String, int> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final today = _dayKey(clock());
    if (prefs.getString(_kDay) != today) {
      prefs
        ..setString(_kDay, today)
        ..remove(_kCounts);
      return {};
    }
    final raw = prefs.getString(_kCounts);
    if (raw == null) return {};
    return (jsonDecode(raw) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, v as int),
    );
  }

  Future<void> increment(String id) =>
      _set({...state, id: (state[id] ?? 0) + 1});

  Future<void> reset(String id) => _set({...state}..remove(id));

  Future<void> _set(Map<String, int> value) async {
    state = value;
    await ref
        .read(sharedPreferencesProvider)
        .setString(_kCounts, jsonEncode(value));
  }
}

final dhikrCountsProvider =
    NotifierProvider<DhikrCountsController, Map<String, int>>(
      DhikrCountsController.new,
    );
