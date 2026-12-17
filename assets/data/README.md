# Quran dataset

`quran.json` is generated — do not edit it by hand.

- **Source:** Tanzil Project, Quran Text (Uthmani) v1.1 — https://tanzil.net — CC BY 3.0
  (verbatim copy with its copyright block: `tool/data/tanzil-uthmani-v1.1.txt`,
  sha256 `bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8`).
- **Regenerate:** `dart run tool/build_quran_json.dart` (fails on any ayah-count mismatch).
- **Only change to the text:** the Basmala that Tanzil prefixes to ayah 1 of 112 surahs is split off
  (the app shows it in the surah header). Nothing else is altered.
- **Format:** `{ "version", "source", "note", "surahs": { "1": ["ayah 1", ...], ... } }`.
- **Independent check (one-off, 2026-12-17):** consonant skeleton compared with Quran.com
  `uthmani_simple`: 6234 of 6236 ayahs identical; the 2 differences (12:39, 12:41) are the known
  spelling variant of «يٰصاحبَي» between the two sources.
- Attribution: shown in the app under More → «مصدر نص القرآن» with a link to tanzil.net, as the licence requires.
