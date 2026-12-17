import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/notifications/web/push_bridge.dart';
import '../domain/reminder_plan.dart';

/// خادم الإشعارات (Cloudflare Worker). يُستبدل بـ `--dart-define=PUSH_API=...`.
const kPushApi = String.fromEnvironment(
  'PUSH_API',
  defaultValue: 'https://noor-wahuda.mawaeedi-server.workers.dev',
);

enum PushPermission { unsupported, needsInstall, notAsked, denied, granted }

/// يرسل قائمة التذكيرات القادمة إلى الخادم ليرسلها في وقتها (Web Push).
/// لا يُرسَل إلا عنوان الإشعار ونصه ووقته، دون أي بيانات شخصية.
class ReminderClient {
  ReminderClient({
    this._bridge = const PushBridge(),
    http.Client? client,
    String? apiBase,
  }) : _client = client ?? http.Client(),
       _apiBase = apiBase ?? kPushApi;

  final PushBridge _bridge;
  final http.Client _client;
  final String _apiBase;

  String? _vapidKey;

  Uri _api(String path) => Uri.parse('$_apiBase/api/$path');

  PushPermission get permission {
    if (!_bridge.isSupported) {
      // iOS لا يتيح الإشعارات إلا للتطبيق المثبَّت على الشاشة الرئيسية.
      return _bridge.isIos && !_bridge.isStandalone
          ? PushPermission.needsInstall
          : PushPermission.unsupported;
    }
    return switch (_bridge.permission) {
      'granted' => PushPermission.granted,
      'denied' => PushPermission.denied,
      _ => PushPermission.notAsked,
    };
  }

  /// يطلب الإذن (يجب أن يُستدعى مباشرة من لمسة المستخدم).
  Future<PushPermission> requestPermission() async {
    if (!_bridge.isSupported) return permission;
    await _bridge.requestPermission();
    return permission;
  }

  /// يستبدل تذكيرات هذا الجهاز على الخادم. يعيد true عند النجاح.
  Future<bool> sync(List<PlannedReminder> reminders) async {
    if (permission != PushPermission.granted) return false;
    try {
      _vapidKey ??= await _fetchVapidKey();
      final subscription = await _bridge.subscribe(_vapidKey!);
      if (subscription == null) return false;
      final response = await _client
          .put(
            _api('reminders'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({
              'subscription': jsonDecode(subscription),
              'reminders': [for (final r in reminders) r.toJson()],
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 300) {
        debugPrint(
          'reminder sync failed (${response.statusCode}) ${response.body}',
        );
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('reminder sync failed: $e');
      return false;
    }
  }

  Future<String> _fetchVapidKey() async {
    final response = await _client
        .get(_api('config'))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw StateError('config ${response.statusCode}');
    }
    return (jsonDecode(response.body)
            as Map<String, Object?>)['vapidPublicKey']!
        as String;
  }
}
