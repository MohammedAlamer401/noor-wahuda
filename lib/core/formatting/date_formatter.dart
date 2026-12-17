import 'digits.dart';

const _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];
const _months = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// مثل «الخميس 17 ديسمبر 2026».
String formatLongDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]} ${digits(d.day)} ${_months[d.month - 1]} ${digits(d.year)}';

String greeting(DateTime now) {
  final h = now.hour;
  if (h < 5) return 'ليلة مباركة';
  if (h < 12) return 'صباح الخير';
  if (h < 17) return 'نهارك مبارك';
  return 'مساء الخير';
}
