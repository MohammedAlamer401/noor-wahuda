import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}

/// يطلب موقع الجهاز من المتصفح (يظهر طلب إذن للمستخدم؛ يُستدعى من لمسة).
Future<GeoPoint?> currentPosition() {
  final done = Completer<GeoPoint?>();
  try {
    final nav = globalContext['navigator'];
    final geo = nav.isA<JSObject>() ? (nav as JSObject)['geolocation'] : null;
    if (geo == null || !geo.isA<JSObject>()) return Future.value(null);
    final options = JSObject()
      ..['enableHighAccuracy'] = false.toJS
      ..['timeout'] = 20000.toJS
      ..['maximumAge'] = 600000.toJS;
    (geo as JSObject).callMethod(
      'getCurrentPosition'.toJS,
      ((JSObject pos) {
        final c = pos['coords'] as JSObject;
        final lat = (c['latitude'] as JSNumber).toDartDouble;
        final lng = (c['longitude'] as JSNumber).toDartDouble;
        if (!done.isCompleted) done.complete(GeoPoint(lat, lng));
      }).toJS,
      ((JSObject _) {
        if (!done.isCompleted) done.complete(null);
      }).toJS,
      options,
    );
  } catch (_) {
    if (!done.isCompleted) done.complete(null);
  }
  return done.future.timeout(
    const Duration(seconds: 25),
    onTimeout: () => null,
  );
}

String? deviceTimeZone() {
  try {
    final intl = globalContext['Intl'] as JSObject;
    final fmt = intl.callMethod<JSObject>('DateTimeFormat'.toJS);
    final opts = fmt.callMethod<JSObject>('resolvedOptions'.toJS);
    return (opts['timeZone'] as JSString).toDart;
  } catch (_) {
    return null;
  }
}
