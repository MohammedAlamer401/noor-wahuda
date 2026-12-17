import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';
import '../data/bookmarks_repository.dart';

final bookmarksRepositoryProvider = Provider<BookmarksRepository>(
  (ref) => BookmarksRepository(ref.watch(sharedPreferencesProvider)),
);

class BookmarksController extends Notifier<List<Bookmark>> {
  @override
  List<Bookmark> build() => ref.watch(bookmarksRepositoryProvider).load();

  bool contains(int surah, int ayah) => state.contains(Bookmark(surah, ayah));

  /// يضيف العلامة إن لم تكن موجودة وإلا يحذفها.
  Future<void> toggle(int surah, int ayah) async {
    final b = Bookmark(surah, ayah);
    state = state.contains(b)
        ? [
            for (final x in state)
              if (x != b) x,
          ]
        : [b, ...state];
    await ref.read(bookmarksRepositoryProvider).save(state);
  }
}

final bookmarksProvider = NotifierProvider<BookmarksController, List<Bookmark>>(
  BookmarksController.new,
);
