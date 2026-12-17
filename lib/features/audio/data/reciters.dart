class Reciter {
  const Reciter(this.id, this.name, this.style, this.folder);

  final String id;
  final String name;
  final String style;

  /// مجلد القارئ في https://everyayah.com/data/ (ملف لكل آية).
  final String folder;

  /// رابط تلاوة آية واحدة. ملف الآية الأولى من كل سورة (عدا التوبة) يبدأ بالبسملة.
  String ayahUrl(int surah, int ayah) =>
      'https://everyayah.com/data/$folder/${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';
}

/// القرّاء المتاحون؛ كلهم برواية حفص عن عاصم، والتلاوة من EveryAyah (everyayah.com).
const List<Reciter> kReciters = [
  Reciter('husary', 'الشيخ محمود خليل الحصري', 'مرتّل', 'Husary_128kbps'),
  Reciter('minshawi', 'الشيخ محمد صديق المنشاوي', 'مرتّل', 'Minshawy_Murattal_128kbps'),
  Reciter('afasy', 'الشيخ مشاري راشد العفاسي', 'مرتّل', 'Alafasy_128kbps'),
  Reciter('basit', 'الشيخ عبد الباسط عبد الصمد', 'مرتّل', 'Abdul_Basit_Murattal_192kbps'),
  Reciter('sudais', 'الشيخ عبد الرحمن السديس', 'مرتّل', 'Abdurrahmaan_As-Sudais_192kbps'),
  Reciter('shuraym', 'الشيخ سعود الشريم', 'مرتّل', 'Saood_ash-Shuraym_128kbps'),
  Reciter('maher', 'الشيخ ماهر المعيقلي', 'مرتّل', 'MaherAlMuaiqly128kbps'),
];

Reciter reciterById(String id) =>
    kReciters.firstWhere((r) => r.id == id, orElse: () => kReciters.first);
