import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/screen_header.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(String icon, String title, String subtitle, String route) =>
        Card(
          child: ListTile(
            onTap: () => context.push(route),
            leading: AppSvgIcon(icon, size: 30),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_left_rounded),
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const ScreenHeader(title: 'المزيد'),
        const SizedBox(height: 16),
        item(
          AppSvgIcons.flag,
          'الختمة والورد اليومي',
          'حدّد مدة ختمتك وتابع وردك',
          AppRoutes.khatma,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.bell,
          'مواقيت الصلاة',
          'أوقات الصلاة واتجاه القبلة بدون إنترنت',
          AppRoutes.prayer,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.bell,
          'التذكيرات والإشعارات',
          'الورد والأذكار ومواقيت الصلاة',
          AppRoutes.reminders,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.check,
          'الحفظ والمراجعة',
          'تابع محفوظك وموعد مراجعة كل سورة',
          AppRoutes.hifz,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.bookmark,
          'العلامات المرجعية',
          'الآيات التي حفظتها للرجوع إليها',
          AppRoutes.bookmarks,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.settings,
          'الإعدادات',
          'المظهر وحجم الخط',
          AppRoutes.settings,
        ),
        const SizedBox(height: 8),
        item(
          AppSvgIcons.info,
          'عن التطبيق',
          'المصادر والتراخيص والخصوصية',
          AppRoutes.about,
        ),
        const SizedBox(height: 28),
        Center(
          child: Text(
            '$kAppName — القرآن الكريم',
            style: context.text.labelMuted,
          ),
        ),
        Center(
          child: Text(
            'يعمل بدون تسجيل دخول وبدون إنترنت',
            style: context.text.caption,
          ),
        ),
      ],
    );
  }
}
