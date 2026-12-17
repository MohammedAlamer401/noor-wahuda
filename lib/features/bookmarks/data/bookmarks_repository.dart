import 'package:shared_preferences/shared_preferences.dart';

/// علامة مرجعية على آية.
class Bookmark {
  const Bookmark(this.surah, this.ayah);

  final int surah;
  final int ayah;

  String get key => '$surah:$ayah';

  static Bookmark? tryParse(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    return s == null || a == null ? null : Bookmark(s, a);
  }

  @override
  bool operator ==(Object other) =>
      other is Bookmark && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

/// تخزين العلامات محلياً، الأحدث أولاً. يمكن استبداله بجدول SQLite لاحقاً دون لمس الواجهة.
class BookmarksRepository {
  BookmarksRepository(this._prefs);

  static const _key = 'bookmarks';

  final SharedPreferences _prefs;

  List<Bookmark> load() => [
    for (final raw in _prefs.getStringList(_key) ?? const <String>[])
      ?Bookmark.tryParse(raw),
  ];

  Future<void> save(List<Bookmark> items) =>
      _prefs.setStringList(_key, [for (final b in items) b.key]);
}
