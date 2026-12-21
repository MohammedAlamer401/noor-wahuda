import 'package:wakelock_plus/wakelock_plus.dart';

/// تطبيق أندرويد وiOS: يمنع انطفاء الشاشة تلقائيًا ما دام القارئ مفتوحًا.
/// (الويب له تنفيذه الخاص في keep_awake_web.dart.)
void setKeepAwake(bool on) {
  WakelockPlus.toggle(enable: on).catchError((_) {});
}
