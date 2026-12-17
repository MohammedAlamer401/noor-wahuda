import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../quran/domain/surah_meta.dart';
import '../../settings/data/settings_repository.dart';
import '../data/reciters.dart';

@immutable
class PlaybackState {
  const PlaybackState({
    this.active = false,
    this.surah = 1,
    this.ayah = 1,
    this.playing = false,
    this.loading = false,
    this.error,
  });

  /// هل بدأ تشغيل (يُظهر المشغّل المصغّر).
  final bool active;
  final int surah;
  final int ayah;
  final bool playing;
  final bool loading;
  final String? error;

  /// مفتاح الآية الجارية (سورة×1000+آية) أو null إن لم يكن هناك تشغيل.
  int? get currentKey => active ? surah * 1000 + ayah : null;

  PlaybackState copyWith({
    bool? active,
    int? surah,
    int? ayah,
    bool? playing,
    bool? loading,
    String? error,
    bool clearError = false,
  }) => PlaybackState(
    active: active ?? this.active,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    playing: playing ?? this.playing,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
  );
}

const _offlineMessage = 'تعذّر التشغيل — تحقق من اتصالك بالإنترنت وحاول مرة أخرى';

/// يشغّل تلاوة السورة آيةً آيةً من [Reciter.ayahUrl]، من آية معيّنة إلى نهاية السورة.
class PlaybackController extends Notifier<PlaybackState> {
  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];
  int _from = 1;

  /// رقم آخر طلب تشغيل؛ تُهمَل أخطاء الطلبات القديمة التي قاطعها طلب أحدث.
  int _gen = 0;

  @override
  PlaybackState build() {
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _player?.dispose();
    });
    // تغيير القارئ أثناء التشغيل يعيد التشغيل من الآية الجارية.
    ref.listen(settingsProvider.select((s) => s.reciterId), (prev, next) {
      if (prev != null && prev != next && state.active) {
        play(state.surah, from: state.ayah);
      }
    });
    return const PlaybackState();
  }

  AudioPlayer _ensure() {
    final existing = _player;
    if (existing != null) return existing;
    final player = _player = AudioPlayer();
    _subs
      ..add(
        player.currentIndexStream.listen((i) {
          if (i != null && state.active) state = state.copyWith(ayah: _from + i);
        }),
      )
      ..add(
        player.playerStateStream.listen((s) {
          if (!state.active) return;
          final busy = s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering;
          final done = s.processingState == ProcessingState.completed;
          state = state.copyWith(
            playing: s.playing && !done,
            loading: busy,
            clearError: s.processingState == ProcessingState.ready,
          );
        }),
      )
      ..add(
        player.playbackEventStream.listen(
          (_) {},
          onError: (Object e, StackTrace st) => _fail(e, st),
        ),
      );
    return player;
  }

  void _fail(Object e, StackTrace st) {
    debugPrint('playback error: $e\n$st');
    state = state.copyWith(playing: false, loading: false, error: _offlineMessage);
  }

  Future<void> _start(AudioPlayer player, int gen) async {
    try {
      await player.play();
    } catch (e, st) {
      if (gen == _gen) _fail(e, st);
    }
  }

  /// يشغّل [surah] من الآية [from] إلى آخر السورة.
  Future<void> play(int surah, {int from = 1}) async {
    final count = surahByNumber(surah).ayahCount;
    from = from.clamp(1, count);
    final reciter = reciterById(ref.read(settingsProvider).reciterId);
    final gen = ++_gen;
    _from = from;
    state = PlaybackState(active: true, surah: surah, ayah: from, loading: true);
    try {
      final player = _ensure();
      await player.setAudioSources([
        for (var a = from; a <= count; a++) AudioSource.uri(Uri.parse(reciter.ayahUrl(surah, a))),
      ], preload: false);
      if (gen != _gen) return;
      unawaited(_start(player, gen));
    } catch (e, st) {
      if (gen == _gen) _fail(e, st);
    }
  }

  Future<void> toggle() async {
    final player = _player;
    if (player == null || !state.active) return;
    if (player.playing) {
      await player.pause();
    } else if (player.processingState == ProcessingState.completed) {
      await play(state.surah, from: 1);
    } else {
      unawaited(player.play());
    }
  }

  Future<void> next() async => _player?.seekToNext();

  Future<void> previous() async => _player?.seekToPrevious();

  Future<void> stop() async {
    await _player?.stop();
    state = const PlaybackState();
  }
}

final playbackProvider = NotifierProvider<PlaybackController, PlaybackState>(
  PlaybackController.new,
);
