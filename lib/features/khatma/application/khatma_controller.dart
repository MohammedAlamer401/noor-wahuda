import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../data/khatma_repository.dart';
import '../domain/khatma_plan.dart';

final khatmaRepositoryProvider = Provider<KhatmaRepository>(
  (ref) => KhatmaRepository(ref.watch(sharedPreferencesProvider)),
);

/// الختمة النشطة (أو `null` إن لم تبدأ بعد). المنطق كله في [KhatmaPlan].
class KhatmaController extends Notifier<KhatmaPlan?> {
  @override
  KhatmaPlan? build() => ref.watch(khatmaRepositoryProvider).load();

  Future<void> start(int days, {DateTime? now}) =>
      _set(KhatmaPlan.create(days: days, now: now ?? DateTime.now()));

  Future<void> addPages(int pages, {DateTime? now}) {
    final plan = state;
    if (plan == null) return Future.value();
    return _set(plan.addPages(pages, now ?? DateTime.now()));
  }

  Future<void> clear() => _set(null);

  Future<void> _set(KhatmaPlan? plan) async {
    state = plan;
    await ref.read(khatmaRepositoryProvider).save(plan);
  }
}

final khatmaProvider = NotifierProvider<KhatmaController, KhatmaPlan?>(
  KhatmaController.new,
);
