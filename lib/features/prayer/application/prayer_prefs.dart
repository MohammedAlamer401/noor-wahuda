import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../domain/prayer_calc.dart';

class PrayerPrefs {
  const PrayerPrefs(this.cityId, this.method);

  final String cityId;
  final CalculationMethod method;

  City get city => cityById(cityId);
}

class PrayerPrefsController extends Notifier<PrayerPrefs> {
  static const _kCity = 'prayer_city';
  static const _kMethod = 'prayer_method';

  @override
  PrayerPrefs build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final city = cityById(prefs.getString(_kCity) ?? 'khartoum');
    final m = prefs.getString(_kMethod);
    return PrayerPrefs(
      city.id,
      CalculationMethod.values.firstWhere(
        (e) => e.name == m,
        orElse: () => city.method,
      ),
    );
  }

  Future<void> setCity(String id) async {
    final c = cityById(id);
    state = PrayerPrefs(c.id, c.method);
    final p = ref.read(sharedPreferencesProvider);
    await p.setString(_kCity, c.id);
    await p.setString(_kMethod, c.method.name);
  }

  Future<void> setMethod(CalculationMethod m) async {
    state = PrayerPrefs(state.cityId, m);
    await ref.read(sharedPreferencesProvider).setString(_kMethod, m.name);
  }
}

final prayerPrefsProvider =
    NotifierProvider<PrayerPrefsController, PrayerPrefs>(
      PrayerPrefsController.new,
    );
