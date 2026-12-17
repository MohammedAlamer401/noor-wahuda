import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// ربط بسيط بـ Media Session API: عنوان التلاوة وأزرار التشغيل على شاشة القفل ومركز التحكم.
class MediaSessionBridge {
  static JSObject? get _session {
    final nav = globalContext['navigator'];
    if (nav == null || !nav.isA<JSObject>()) return null;
    final s = (nav as JSObject)['mediaSession'];
    return s != null && s.isA<JSObject>() ? s as JSObject : null;
  }

  static void setMetadata({required String title, required String artist}) {
    try {
      final session = _session;
      final ctor = globalContext['MediaMetadata'];
      if (session == null || ctor == null) return;
      final init = JSObject()
        ..['title'] = title.toJS
        ..['artist'] = artist.toJS
        ..['album'] = 'نور وهدى — القرآن الكريم'.toJS;
      session['metadata'] = (ctor as JSFunction).callAsConstructor<JSObject>(
        init,
      );
    } catch (_) {}
  }

  static void setPlaying(bool playing) {
    try {
      _session?['playbackState'] = (playing ? 'playing' : 'paused').toJS;
    } catch (_) {}
  }

  static void setHandlers({
    required void Function() onPlay,
    required void Function() onPause,
    required void Function() onNext,
    required void Function() onPrevious,
  }) {
    try {
      final session = _session;
      if (session == null) return;
      void set(String action, void Function() cb) {
        session.callMethod(
          'setActionHandler'.toJS,
          action.toJS,
          (() => cb()).toJS,
        );
      }

      set('play', onPlay);
      set('pause', onPause);
      set('nexttrack', onNext);
      set('previoustrack', onPrevious);
    } catch (_) {}
  }

  static void clear() {
    try {
      final session = _session;
      if (session == null) return;
      session['metadata'] = null;
      session['playbackState'] = 'none'.toJS;
    } catch (_) {}
  }
}
