import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

/// مصدر التفسير المفضَّل في شاشة التفسير (muyassar | jalalayn).
class TafsirChoice extends Notifier<String> {
  static const _k = 'tafsir_id';

  @override
  String build() =>
      ref.watch(sharedPreferencesProvider).getString(_k) ?? 'muyassar';

  Future<void> set(String id) async {
    state = id;
    await ref.read(sharedPreferencesProvider).setString(_k, id);
  }
}

final tafsirChoiceProvider = NotifierProvider<TafsirChoice, String>(
  TafsirChoice.new,
);
