import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../application/prayer_prefs.dart';
import '../domain/prayer_calc.dart';

String _hm(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '${digits(h)}:$m ${t.hour < 12 ? 'ص' : 'م'}';
}

String _remaining(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  return h > 0 ? '${digits(h)} س و${digits(m)} د' : '${digits(m)} دقيقة';
}

class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key});

  @override
  ConsumerState<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends ConsumerState<PrayerScreen> {
  late final Timer _tick = Timer.periodic(const Duration(seconds: 30), (_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // المؤقّت يبدأ عند أول قراءة لـ _tick (late final).
    final _ = _tick;
    final prefs = ref.watch(prayerPrefsProvider);
    final now = DateTime.now();
    final city = prefs.city;
    var times = calculate(city, prefs.method, now);
    var next = times.next(now);
    var nextIsTomorrow = false;
    if (next == null) {
      final tomorrow = calculate(
        city,
        prefs.method,
        now.add(const Duration(days: 1)),
      );
      next = tomorrow.times.entries.first;
      nextIsTomorrow = true;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Card(
            color: p.primary,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'الصلاة القادمة',
                    style: AppTextStyles.style(
                      13,
                      FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    prayerName(next.key),
                    style: AppTextStyles.style(
                      30,
                      FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${_hm(next.value)}${nextIsTomorrow ? ' (غدًا)' : ''} • بعد ${_remaining(next.value.difference(now))}',
                    style: AppTextStyles.style(
                      15,
                      FontWeight.w600,
                      color: p.accentSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final e in times.times.entries)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: !nextIsTomorrow && e.key == next.key
                      ? p.primary
                      : p.border,
                  width: !nextIsTomorrow && e.key == next.key ? 1.5 : 1,
                ),
              ),
              child: ListTile(
                title: Text(prayerName(e.key)),
                trailing: Text(
                  _hm(e.value),
                  style: AppTextStyles.tabular(
                    AppTextStyles.style(
                      17,
                      FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.my_location_rounded),
                  title: const Text('تحديد موقعي تلقائيًا'),
                  subtitle: const Text(
                    'يستعمل موقع جهازك مرة واحدة ويحفظه عليه فقط',
                  ),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final result = await ref
                        .read(prayerPrefsProvider.notifier)
                        .useCurrentLocation();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          result == LocateResult.ok
                              ? 'تم تحديد موقعك'
                              : 'تعذّر تحديد الموقع — اسمح للتطبيق بالموقع من إعدادات الجهاز أو اختر مدينتك يدويًا.',
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: const Text('المدينة'),
                  subtitle: Text(
                    city.id == kGpsCityId
                        ? '${city.name} — ${city.country} (تلقائي)'
                        : '${city.name} — ${city.country}',
                  ),
                  trailing: const Icon(Icons.expand_more_rounded),
                  onTap: () => _pickCity(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: const Text('طريقة الحساب'),
                  subtitle: Text(
                    kMethodNames[prefs.method] ?? prefs.method.name,
                  ),
                  trailing: const Icon(Icons.expand_more_rounded),
                  onTap: () => _pickMethod(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.explore_rounded),
                  title: const Text('اتجاه القبلة'),
                  subtitle: Text(
                    '${digits(qiblaDegrees(city).round())}° من الشمال مع عقارب الساعة',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'تُحسب الأوقات على جهازك دون إنترنت، وتُعرض بتوقيت جهازك؛ اختر مدينتك أو اضغط «تحديد موقعي تلقائيًا». الطريقة الافتراضية لليبيا «رابطة العالم الإسلامي»؛ غيّرها من «طريقة الحساب» لتطابق تقويم مسجدك. الحساب فلكي ويختلف قليلًا عن التقاويم المحلية، فاحتط بدقيقة أو دقيقتين.',
            style: context.text.caption,
          ),
        ],
      ),
    );
  }

  void _pickCity(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .7,
      builder: (_, controller) => ListView(
        controller: controller,
        children: [
          for (final c in kCities)
            ListTile(
              title: Text(c.name),
              subtitle: Text(c.country),
              selected: c.id == ref.read(prayerPrefsProvider).cityId,
              onTap: () {
                ref.read(prayerPrefsProvider.notifier).setCity(c.id);
                Navigator.of(sheet).pop();
              },
            ),
        ],
      ),
    ),
  );

  void _pickMethod(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in kMethodNames.entries)
            ListTile(
              title: Text(e.value),
              leading: Icon(
                e.key == ref.read(prayerPrefsProvider).method
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: context.palette.primary,
              ),
              onTap: () {
                ref.read(prayerPrefsProvider.notifier).setMethod(e.key);
                Navigator.of(sheet).pop();
              },
            ),
        ],
      ),
    ),
  );
}
