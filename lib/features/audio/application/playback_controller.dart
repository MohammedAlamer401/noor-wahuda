import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../settings/data/settings_repository.dart';
import 'package:http/http.dart' as http;

import '../data/media_session.dart';
import '../data/reciters.dart';
import 'reciter_library.dart';
import '../../quran/domain/surah_meta.dart';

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

const _offlineMessage =
    'تعذّر التشغيل — تحقق من اتصالك بالإنترنت وحاول مرة أخرى';

/// يشغّل السورة كاملةً من ملف واحد متصل (بلا فواصل بين الآيات)، ويحسب الآية الجارية من موضع التشغيل
/// بتوقيت مضمَّن في التطبيق. ملف واحد يعني أيضًا أن التشغيل يستمر في الخلفية وعلى شاشة القفل.
class PlaybackController extends Notifier<PlaybackState> {
  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subs = [];
  SurahAudio? _audio;
  final _http = http.Client();

  /// رقم آخر طلب تشغيل؛ تُهمَل أخطاء الطلبات القديمة التي قاطعها طلب أحدث.
  int _gen = 0;

  @override
  PlaybackState build() {
    ref.onDispose(() {
      for (final s in _subs) {
        s.cancel();
      }
      _player?.dispose();
      MediaSessionBridge.clear();
    });
    // تجهيز توقيت القارئ مسبقًا ليبدأ التشغيل فور اللمسة (iOS يشترط ذلك).
    ref.listen(settingsProvider.select((s) => s.reciterId), (prev, next) {
      final r = ref.read(currentReciterProvider);
      if (!r.isCustom) ref.read(reciterTimingsProvider(r.id));
      if (prev != null && prev != next && state.active) {
        play(state.surah, from: state.ayah);
      }
    }, fireImmediately: true);
    return const PlaybackState();
  }

  AudioPlayer _ensure() {
    final existing = _player;
    if (existing != null) return existing;
    final player = _player = AudioPlayer();
    _subs
      ..add(
        player.positionStream.listen((pos) {
          final audio = _audio;
          if (audio == null || !state.active) return;
          final a = audio.ayahAt(pos.inMilliseconds);
          if (a != state.ayah) {
            state = state.copyWith(ayah: a);
            _publishMeta();
          }
        }),
      )
      ..add(
        player.playerStateStream.listen((s) {
          if (!state.active) return;
          final busy =
              s.processingState == ProcessingState.loading ||
              s.processingState == ProcessingState.buffering;
          final done = s.processingState == ProcessingState.completed;
          state = state.copyWith(
            playing: s.playing && !done,
            loading: busy,
            clearError: s.processingState == ProcessingState.ready,
          );
          MediaSessionBridge.setPlaying(state.playing);
        }),
      )
      ..add(
        player.playbackEventStream.listen(
          (_) {},
          onError: (Object e, StackTrace st) => _fail(e, st),
        ),
      );
    MediaSessionBridge.setHandlers(
      onPlay: () => toggle(),
      onPause: () => toggle(),
      onNext: next,
      onPrevious: previous,
    );
    return player;
  }

  void _publishMeta() {
    final reciter = ref.read(currentReciterProvider);
    MediaSessionBridge.setMetadata(
      title: 'سورة ${surahByNumber(state.surah).name} — الآية ${state.ayah}',
      artist: reciter.name,
    );
  }

  void _fail(Object e, StackTrace st) {
    debugPrint('playback error: $e\n$st');
    state = state.copyWith(
      playing: false,
      loading: false,
      error: _offlineMessage,
    );
  }

  /// يشغّل [surah] متصلةً، ابتداءً من الآية [from].
  Future<void> play(int surah, {int from = 1}) async {
    final reciter = ref.read(currentReciterProvider);
    final gen = ++_gen;
    state = PlaybackState(
      active: true,
      surah: surah,
      ayah: from,
      loading: true,
    );
    try {
      final SurahAudio loaded;
      if (reciter.isCustom) {
        loaded = await fetchMp3QuranAudio(_http, reciter, surah);
      } else {
        loaded = (await ref.read(
          reciterTimingsProvider(reciter.id).future,
        )).surah(surah);
      }
      if (gen != _gen) return;
      final audio = _audio = loaded;
      final ayah = from.clamp(1, audio.ayahCount);
      state = state.copyWith(ayah: ayah);
      _publishMeta();
      final player = _ensure();
      // نوقف السابق صراحةً قبل تحميل غيره، وإلا بقي الملف القديم يُشغَّل في المتصفح.
      await player.stop();
      if (gen != _gen) return;
      await player.setAudioSource(
        AudioSource.uri(Uri.parse(audio.url)),
        initialPosition: audio.startOf(ayah),
        preload: false,
      );
      if (gen != _gen) return;
      unawaited(
        player.play().catchError((Object e, StackTrace st) {
          if (gen == _gen) _fail(e, st);
        }),
      );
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

  /// الآية التالية (أو السابقة) داخل نفس الملف: قفزة في الموضع لا تحميل جديد.
  Future<void> next() async => _seekAyah(state.ayah + 1);

  Future<void> previous() async {
    final audio = _audio;
    final player = _player;
    if (audio == null || player == null) return;
    // إن مضت ثوانٍ على الآية الحالية فالسابق يعيدها من أولها، وإلا فالآية التي قبلها.
    final into = player.position - audio.startOf(state.ayah);
    await _seekAyah(into.inSeconds >= 3 ? state.ayah : state.ayah - 1);
  }

  Future<void> _seekAyah(int ayah) async {
    final audio = _audio;
    final player = _player;
    if (audio == null || player == null || !state.active) return;
    final target = ayah.clamp(1, audio.ayahCount);
    state = state.copyWith(ayah: target);
    _publishMeta();
    await player.seek(audio.startOf(target));
  }

  Future<void> stop() async {
    _gen++;
    await _player?.stop();
    MediaSessionBridge.clear();
    state = const PlaybackState();
  }
}

final playbackProvider = NotifierProvider<PlaybackController, PlaybackState>(
  PlaybackController.new,
);
