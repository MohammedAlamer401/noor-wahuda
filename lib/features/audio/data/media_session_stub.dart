/// لا شيء خارج المتصفح (التطبيق الأصلي سيستعمل just_audio_background لاحقًا).
class MediaSessionBridge {
  static void setMetadata({required String title, required String artist}) {}
  static void setPlaying(bool playing) {}
  static void setHandlers({
    required void Function() onPlay,
    required void Function() onPause,
    required void Function() onNext,
    required void Function() onPrevious,
  }) {}
  static void clear() {}
}
