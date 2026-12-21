import 'dart:js_interop';

@JS('setKeepAwake')
external void _setKeepAwake(bool on);

/// يمنع انطفاء الشاشة تلقائيًا أثناء القراءة (Wake Lock، وفيديو صامت بديلًا في iPhone).
void setKeepAwake(bool on) {
  try {
    _setKeepAwake(on);
  } catch (_) {}
}
