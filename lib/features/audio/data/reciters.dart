class Reciter {
  const Reciter(this.id, this.name, this.style);

  final String id;
  final String name;
  final String style;
}

/// قائمة القرّاء. مصادر الصوت وتراخيصها تُحسم قبل ربط التشغيل (وثيقة الدراسة §61، المرحلة 0).
const List<Reciter> kReciters = [
  Reciter('husary', 'الشيخ محمود خليل الحصري', 'المصحف المجود'),
  Reciter('minshawi', 'الشيخ محمد صديق المنشاوي', 'المصحف المرتل'),
  Reciter('afasy', 'الشيخ مشاري راشد العفاسي', 'المصحف المرتل'),
  Reciter('basit', 'الشيخ عبد الباسط عبد الصمد', 'المصحف المجود'),
];

Reciter reciterById(String id) =>
    kReciters.firstWhere((r) => r.id == id, orElse: () => kReciters.first);
