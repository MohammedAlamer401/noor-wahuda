import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

/// آخر موضع قراءة (سورة + آية)، محفوظ محلياً.
class LastRead {
  const LastRead(this.surah, this.ayah);

  final int surah;
  final int ayah;
}

class LastReadController extends Notifier<LastRead> {
  static const _kSurah = 'last_surah';
  static const _kAyah = 'last_ayah';

  @override
  LastRead build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return LastRead(prefs.getInt(_kSurah) ?? 1, prefs.getInt(_kAyah) ?? 1);
  }

  Future<void> set(int surah, int ayah) async {
    state = LastRead(surah, ayah);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_kSurah, surah);
    await prefs.setInt(_kAyah, ayah);
  }
}

final lastReadProvider = NotifierProvider<LastReadController, LastRead>(
  LastReadController.new,
);
