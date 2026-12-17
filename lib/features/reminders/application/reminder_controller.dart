import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer/application/prayer_prefs.dart';
import '../../prayer/domain/prayer_calc.dart';
import '../../settings/data/settings_repository.dart';
import '../data/reminder_client.dart';
import '../domain/reminder_plan.dart';

final reminderClientProvider = Provider<ReminderClient>(
  (ref) => ReminderClient(),
);

class ReminderState {
  const ReminderState({
    this.settings = const ReminderSettings(),
    this.permission = PushPermission.unsupported,
    this.syncedAt,
    this.lastSyncFailed = false,
  });

  final ReminderSettings settings;
  final PushPermission permission;
  final DateTime? syncedAt;
  final bool lastSyncFailed;

  ReminderState copyWith({
    ReminderSettings? settings,
    PushPermission? permission,
    DateTime? syncedAt,
    bool? lastSyncFailed,
  }) => ReminderState(
    settings: settings ?? this.settings,
    permission: permission ?? this.permission,
    syncedAt: syncedAt ?? this.syncedAt,
    lastSyncFailed: lastSyncFailed ?? this.lastSyncFailed,
  );
}

class ReminderController extends Notifier<ReminderState> {
  static const _key = 'reminders_v1';
  Timer? _debounce;

  @override
  ReminderState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    var settings = const ReminderSettings();
    final raw = prefs.getString(_key);
    if (raw != null) {
      try {
        settings = ReminderSettings.fromJson(
          jsonDecode(raw) as Map<String, Object?>,
        );
      } catch (_) {}
    }
    // تغيير المدينة أو طريقة الحساب يغيّر مواقيت الصلاة فنعيد المزامنة.
    ref.listen(prayerPrefsProvider, (_, _) => _scheduleSync());
    ref.onDispose(() => _debounce?.cancel());
    final client = ref.read(reminderClientProvider);
    // تجديد التذكيرات (14 يومًا قادمة) عند كل فتح للتطبيق.
    Future<void>(() => _scheduleSync(immediately: true));
    return ReminderState(settings: settings, permission: client.permission);
  }

  Future<void> update(ReminderSettings next) async {
    state = state.copyWith(settings: next);
    await ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(next.toJson()));
    _scheduleSync();
  }

  /// يطلب إذن الإشعارات (من لمسة). يعيد الحالة بعد الطلب.
  Future<PushPermission> askPermission() async {
    final p = await ref.read(reminderClientProvider).requestPermission();
    state = state.copyWith(permission: p);
    if (p == PushPermission.granted) _scheduleSync(immediately: true);
    return p;
  }

  void _scheduleSync({bool immediately = false}) {
    _debounce?.cancel();
    _debounce = Timer(
      immediately ? Duration.zero : const Duration(milliseconds: 500),
      () => unawaited(syncNow()),
    );
  }

  List<PlannedReminder> currentPlan({DateTime? now}) {
    final prefs = ref.read(prayerPrefsProvider);
    return planReminders(
      now: now ?? DateTime.now(),
      settings: state.settings,
      prayerDay: (day) => calculate(prefs.city, prefs.method, day),
      cityName: prefs.city.name,
    );
  }

  Future<void> syncNow() async {
    final client = ref.read(reminderClientProvider);
    final permission = client.permission;
    if (permission != state.permission) {
      state = state.copyWith(permission: permission);
    }
    if (permission != PushPermission.granted) return;
    // قائمة فارغة تحذف تذكيرات الجهاز من الخادم عند إيقاف كل الخيارات.
    final ok = await client.sync(currentPlan());
    state = state.copyWith(
      syncedAt: ok ? DateTime.now() : null,
      lastSyncFailed: !ok,
    );
  }

  /// إشعار تجريبي بعد ثوانٍ، للتأكد أن الإشعارات تصل إلى هذا الجهاز.
  Future<bool> sendTest() async {
    final client = ref.read(reminderClientProvider);
    if (client.permission != PushPermission.granted) return false;
    final at = DateTime.now().add(const Duration(seconds: 25));
    final plan = [
      ...currentPlan(),
      PlannedReminder(
        900000000 + at.second,
        at,
        'نور وهدى',
        'هذا إشعار تجريبي — الإشعارات تعمل على جهازك ✓',
      ),
    ];
    return client.sync(plan);
  }
}

final reminderControllerProvider =
    NotifierProvider<ReminderController, ReminderState>(ReminderController.new);
