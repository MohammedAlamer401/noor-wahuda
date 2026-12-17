import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/khatma_plan.dart';

/// تخزين خطة الختمة النشطة محلياً (خطة واحدة).
class KhatmaRepository {
  KhatmaRepository(this._prefs);

  static const _key = 'khatma_plan';

  final SharedPreferences _prefs;

  KhatmaPlan? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return KhatmaPlan.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(KhatmaPlan? plan) => plan == null
      ? _prefs.remove(_key)
      : _prefs.setString(_key, jsonEncode(plan.toMap()));
}
