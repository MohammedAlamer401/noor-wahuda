import 'package:adhan/adhan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/location_bridge.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/prayer_calc.dart';

/// معرّف «موقعي الحالي» المحدَّد تلقائيًا بدل اختيار مدينة من القائمة.
const kGpsCityId = 'gps';

class PrayerPrefs {
  const PrayerPrefs(this.cityId, this.method, {this.gps});

  final String cityId;
  final CalculationMethod method;

  /// إحداثيات الموقع المحدَّد تلقائيًا (حين يكون [cityId] = gps) واسم أقرب مدينة.
  final ({double lat, double lng, String name, String country})? gps;

  City get city {
    final g = gps;
    if (cityId == kGpsCityId && g != null) {
      return City(kGpsCityId, g.name, g.country, g.lat, g.lng, method);
    }
    return cityById(cityId);
  }
}

enum LocateResult { ok, denied }

class PrayerPrefsController extends Notifier<PrayerPrefs> {
  static const _kCity = 'prayer_city';
  static const _kMethod = 'prayer_method';
  static const _kGps = 'prayer_gps';

  @override
  PrayerPrefs build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final m = prefs.getString(_kMethod);
    CalculationMethod methodFor(City c) => CalculationMethod.values.firstWhere(
      (e) => e.name == m,
      orElse: () => c.method,
    );

    final savedCity = prefs.getString(_kCity);
    if (savedCity == kGpsCityId) {
      final parts = (prefs.getString(_kGps) ?? '').split('|');
      if (parts.length == 4) {
        final lat = double.tryParse(parts[0]), lng = double.tryParse(parts[1]);
        if (lat != null && lng != null) {
          final near = nearestCity(lat, lng);
          return PrayerPrefs(
            kGpsCityId,
            methodFor(near),
            gps: (lat: lat, lng: lng, name: parts[2], country: parts[3]),
          );
        }
      }
    }
    // أول تشغيل: نخمّن المدينة من المنطقة الزمنية للجهاز بدل افتراض مدينة ثابتة.
    final city = cityById(
      savedCity != null && savedCity != kGpsCityId
          ? savedCity
          : (cityIdFromTimeZone(deviceTimeZone()) ?? 'khartoum'),
    );
    return PrayerPrefs(city.id, methodFor(city));
  }

  Future<void> setCity(String id) async {
    final c = cityById(id);
    state = PrayerPrefs(c.id, c.method);
    final p = ref.read(sharedPreferencesProvider);
    await p.setString(_kCity, c.id);
    await p.setString(_kMethod, c.method.name);
  }

  Future<void> setMethod(CalculationMethod m) async {
    state = PrayerPrefs(state.cityId, m, gps: state.gps);
    await ref.read(sharedPreferencesProvider).setString(_kMethod, m.name);
  }

  /// يحدّد موقع الجهاز تلقائيًا. الإحداثيات تبقى على الجهاز ولا تُرسل لأي خادم.
  Future<LocateResult> useCurrentLocation() async {
    final pos = await currentPosition();
    if (pos == null) return LocateResult.denied;
    final near = nearestCity(pos.lat, pos.lng);
    // قريب من مدينة معروفة (≤ 25 كم) نسمّيه باسمها، وإلا «قرب <أقرب مدينة>».
    final close = approxKm(pos.lat, pos.lng, near.lat, near.lng) <= 25;
    final name = close ? near.name : 'موقعي (قرب ${near.name})';
    state = PrayerPrefs(
      kGpsCityId,
      near.method,
      gps: (lat: pos.lat, lng: pos.lng, name: name, country: near.country),
    );
    final p = ref.read(sharedPreferencesProvider);
    await p.setString(_kCity, kGpsCityId);
    await p.setString(_kMethod, near.method.name);
    await p.setString(_kGps, '${pos.lat}|${pos.lng}|$name|${near.country}');
    return LocateResult.ok;
  }
}

final prayerPrefsProvider =
    NotifierProvider<PrayerPrefsController, PrayerPrefs>(
      PrayerPrefsController.new,
    );
