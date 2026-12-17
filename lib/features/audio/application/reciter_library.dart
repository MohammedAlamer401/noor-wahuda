import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../data/reciters.dart';

/// القرّاء الذين أضافهم المستخدم من mp3quran.net (تُحفظ على الجهاز).
class CustomRecitersController extends Notifier<List<Reciter>> {
  static const _key = 'custom_reciters_v1';

  @override
  List<Reciter> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_key);
    if (raw == null) return const [];
    try {
      return [
        for (final e in jsonDecode(raw) as List<dynamic>) ?Reciter.fromJson(e),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _save() => ref
      .read(sharedPreferencesProvider)
      .setString(_key, jsonEncode([for (final r in state) r.toJson()]));

  Future<void> add(Reciter r) async {
    if (state.any((x) => x.id == r.id)) return;
    state = [...state, r];
    await _save();
  }

  Future<void> remove(String id) async {
    state = [
      for (final r in state)
        if (r.id != id) r,
    ];
    await _save();
    // لو كان المحذوف هو القارئ الحالي نعود للقارئ الأول.
    if (ref.read(settingsProvider).reciterId == id) {
      await ref.read(settingsProvider.notifier).setReciter(kReciters.first.id);
    }
  }
}

final customRecitersProvider =
    NotifierProvider<CustomRecitersController, List<Reciter>>(
      CustomRecitersController.new,
    );

final allRecitersProvider = Provider<List<Reciter>>(
  (ref) => [...kReciters, ...ref.watch(customRecitersProvider)],
);

/// القارئ المختار حاليًا (يعود للأول إن لم يوجد).
final currentReciterProvider = Provider<Reciter>((ref) {
  final id = ref.watch(settingsProvider.select((s) => s.reciterId));
  final all = ref.watch(allRecitersProvider);
  return all.firstWhere((r) => r.id == id, orElse: () => all.first);
});

/// قائمة قرّاء mp3quran.net (برواية حفص وبمصحف كامل) للإضافة.
class RemoteReciter {
  const RemoteReciter(this.read, this.name, this.rewaya, this.folderUrl);

  final int read;
  final String name;
  final String rewaya;
  final String folderUrl;

  /// وسم يميّز تسجيلات القارئ الواحد (r1 وr2...).
  String get variant => folderUrl.split('/').where((p) => p.isNotEmpty).last;

  Reciter toReciter() => Reciter(
    'mq$read',
    'الشيخ $name',
    'مرتّل',
    readId: read,
    folderUrl: folderUrl,
  );
}
