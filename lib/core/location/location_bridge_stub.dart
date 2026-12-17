class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat;
  final double lng;
}

/// خارج المتصفح لا يوجد تحديد موقع بعد (يُضاف مع التطبيق الأصلي).
Future<GeoPoint?> currentPosition() async => null;

/// المنطقة الزمنية للجهاز مثل Africa/Tripoli، أو null إن لم تتوفر.
String? deviceTimeZone() => null;
