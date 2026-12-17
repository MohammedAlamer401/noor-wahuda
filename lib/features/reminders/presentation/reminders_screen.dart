import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../../prayer/application/prayer_prefs.dart';
import '../application/reminder_controller.dart';
import '../data/reminder_client.dart';
import '../domain/reminder_plan.dart';

String _clock(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  return '${digits(h12)}:${m.toString().padLeft(2, '0')} ${h < 12 ? 'ص' : 'م'}';
}

/// التذكيرات: الورد اليومي وأذكار الصباح والمساء وتنبيه مواقيت الصلاة.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(reminderControllerProvider);
    final ctrl = ref.read(reminderControllerProvider.notifier);
    final s = state.settings;
    final city = ref.watch(prayerPrefsProvider).city;
    final granted = state.permission == PushPermission.granted;

    Future<void> toggle(bool on, ReminderSettings Function(bool) apply) async {
      // الإذن يُطلب مباشرة من اللمسة (شرط Safari)، ثم يُحفظ الاختيار.
      if (on && state.permission == PushPermission.notAsked) {
        final result = await ctrl.askPermission();
        if (result != PushPermission.granted) return;
      }
      if (on &&
          state.permission != PushPermission.granted &&
          state.permission != PushPermission.notAsked) {
        return;
      }
      await ctrl.update(apply(on));
    }

    Future<void> pickTime(
      int current,
      ReminderSettings Function(int) apply,
    ) async {
      final t = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
        helpText: 'اختر وقت التذكير',
        cancelText: 'إلغاء',
        confirmText: 'حفظ',
      );
      if (t != null) await ctrl.update(apply(t.hour * 60 + t.minute));
    }

    Widget row({
      required String title,
      required String subtitle,
      required bool value,
      required ValueChanged<bool> onChanged,
      int? minutes,
      VoidCallback? onTime,
    }) {
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Column(
          children: [
            SwitchListTile(
              value: value,
              onChanged:
                  state.permission == PushPermission.needsInstall ||
                      state.permission == PushPermission.unsupported ||
                      state.permission == PushPermission.denied
                  ? null
                  : onChanged,
              title: Text(
                title,
                style: AppTextStyles.style(
                  16,
                  FontWeight.w700,
                  color: p.textPrimary,
                ),
              ),
              subtitle: Text(subtitle, style: context.text.caption),
            ),
            if (value && minutes != null)
              ListTile(
                dense: true,
                leading: const Icon(Icons.schedule_rounded),
                title: Text('الوقت: ${_clock(minutes)}'),
                trailing: const Icon(Icons.edit_outlined, size: 18),
                onTap: onTime,
              ),
          ],
        ),
      );
    }

    final (
      IconData icon,
      Color color,
      String headline,
      String detail,
    ) = switch (state.permission) {
      PushPermission.granted => (
        Icons.notifications_active_rounded,
        p.primary,
        'الإشعارات مفعّلة على هذا الجهاز',
        state.lastSyncFailed
            ? 'تعذّر الاتصال بالخادم الآن؛ ستُعاد المحاولة عند فتح التطبيق مع اتصال بالإنترنت.'
            : 'اختر ما تريد التذكير به بالأسفل.',
      ),
      PushPermission.needsInstall => (
        Icons.add_to_home_screen_rounded,
        p.accent,
        'أضف التطبيق إلى الشاشة الرئيسية أولًا',
        'في iPhone لا تعمل الإشعارات إلا للتطبيق المثبَّت: افتح الرابط في Safari ← زر المشاركة ← «إضافة إلى الشاشة الرئيسية»، ثم افتح «نور وهدى» من أيقونته.',
      ),
      PushPermission.denied => (
        Icons.notifications_off_rounded,
        p.error,
        'الإشعارات محظورة',
        'فعّلها من إعدادات الجهاز ← الإشعارات ← نور وهدى، ثم ارجع هنا.',
      ),
      PushPermission.unsupported => (
        Icons.info_outline_rounded,
        p.textSecondary,
        'هذا المتصفح لا يدعم الإشعارات',
        'جرّب Safari أو Chrome، وفي iPhone ثبّت التطبيق على الشاشة الرئيسية.',
      ),
      PushPermission.notAsked => (
        Icons.notifications_none_rounded,
        p.accent,
        'فعّل الإشعارات لتصلك التذكيرات',
        'سيطلب الجهاز إذنك عند تفعيل أول تذكير.',
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('التذكيرات والإشعارات')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: color, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          style: AppTextStyles.style(
                            16,
                            FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(detail, style: context.text.caption),
                        if (state.permission == PushPermission.notAsked) ...[
                          const SizedBox(height: 10),
                          FilledButton(
                            onPressed: ctrl.askPermission,
                            child: const Text('السماح بالإشعارات'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          row(
            title: 'الورد اليومي',
            subtitle: 'تذكير يومي بقراءة وردك من القرآن',
            value: s.wird,
            onChanged: (v) => toggle(v, (on) => s.copyWith(wird: on)),
            minutes: s.wirdMinutes,
            onTime: () =>
                pickTime(s.wirdMinutes, (m) => s.copyWith(wirdMinutes: m)),
          ),
          row(
            title: 'أذكار الصباح',
            subtitle: 'تذكير يومي بأذكار الصباح',
            value: s.morning,
            onChanged: (v) => toggle(v, (on) => s.copyWith(morning: on)),
            minutes: s.morningMinutes,
            onTime: () => pickTime(
              s.morningMinutes,
              (m) => s.copyWith(morningMinutes: m),
            ),
          ),
          row(
            title: 'أذكار المساء',
            subtitle: 'تذكير يومي بأذكار المساء',
            value: s.evening,
            onChanged: (v) => toggle(v, (on) => s.copyWith(evening: on)),
            minutes: s.eveningMinutes,
            onTime: () => pickTime(
              s.eveningMinutes,
              (m) => s.copyWith(eveningMinutes: m),
            ),
          ),
          row(
            title: 'مواقيت الصلاة',
            subtitle: 'تنبيه عند دخول وقت كل صلاة — مدينة ${city.name}',
            value: s.prayers,
            onChanged: (v) => toggle(v, (on) => s.copyWith(prayers: on)),
          ),
          Card(
            child: ListTile(
              title: const Text('تنبيه قبل الصلاة'),
              subtitle: Text(
                s.beforeMinutes == 0
                    ? 'بلا تنبيه مسبق'
                    : 'قبل كل صلاة بـ ${digits(s.beforeMinutes)} دقيقة',
              ),
              trailing: const Icon(Icons.arrow_drop_down_rounded),
              onTap: () async {
                final choice = await showDialog<int>(
                  context: context,
                  builder: (ctx) => SimpleDialog(
                    title: const Text('التنبيه قبل الصلاة'),
                    children: [
                      for (final m in const [0, 5, 10, 15, 20, 30])
                        SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, m),
                          child: Text(
                            m == 0
                                ? 'بلا تنبيه مسبق'
                                : 'قبل ${digits(m)} دقيقة',
                          ),
                        ),
                    ],
                  ),
                );
                if (choice == null) return;
                if (choice > 0 && !granted) {
                  final r = await ctrl.askPermission();
                  if (r != PushPermission.granted) return;
                }
                await ctrl.update(s.copyWith(beforeMinutes: choice));
              },
            ),
          ),
          if (granted) ...[
            const SizedBox(height: 4),
            OutlinedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final ok = await ctrl.sendTest();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'سيصلك إشعار تجريبي خلال ثوانٍ. إن لم يصل فاترك التطبيق مفتوحًا في الخلفية وانتظر دقيقة.'
                          : 'تعذّر الاتصال بالخادم؛ تحقق من الإنترنت.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.send_rounded),
              label: const Text('إرسال إشعار تجريبي'),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'كيف تعمل: يحسب التطبيق تذكيرات الأيام الـ14 القادمة ويرسلها إلى خادم الإشعارات ليُرسلها لك في وقتها، '
            'وتتجدد تلقائيًا كلما فتحت التطبيق (افتحه مرة كل أسبوعين على الأقل). '
            'لا يُرسَل إلا نص التذكير ووقته، بلا أي بيانات شخصية. الأوقات بتوقيت جهازك. '
            'قد يتأخر الإشعار دقيقة أحيانًا.',
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}
