import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/settings_kit.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(String icon, String title, String subtitle, String route) =>
        SettingsTile(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: () => context.push(route),
        );

    return SettingsPage(
      title: 'المزيد',
      footer: Column(
        children: [
          Text('$kAppName — القرآن الكريم', style: context.text.labelMuted),
          Text(
            'يعمل بدون تسجيل دخول وبدون إنترنت',
            style: context.text.caption,
          ),
        ],
      ),
      children: [
        SettingsSection(
          title: 'القرآن',
          children: [
            item(
              AppSvgIcons.flag,
              'الختمة والورد اليومي',
              'حدّد مدة ختمتك وتابع وردك',
              AppRoutes.khatma,
            ),
            item(
              AppSvgIcons.check,
              'الحفظ والمراجعة',
              'تابع محفوظك وموعد مراجعة كل سورة',
              AppRoutes.hifz,
            ),
            item(
              AppSvgIcons.bookmark,
              'العلامات المرجعية',
              'الآيات التي حفظتها للرجوع إليها',
              AppRoutes.bookmarks,
            ),
          ],
        ),
        SettingsSection(
          title: 'الصلاة والتذكير',
          children: [
            item(
              AppSvgIcons.mosque,
              'مواقيت الصلاة',
              'أوقات الصلاة واتجاه القبلة بدون إنترنت',
              AppRoutes.prayer,
            ),
            item(
              AppSvgIcons.bell,
              'التذكيرات والإشعارات',
              'الورد والأذكار ومواقيت الصلاة',
              AppRoutes.reminders,
            ),
          ],
        ),
        SettingsSection(
          title: 'التطبيق',
          children: [
            item(
              AppSvgIcons.settings,
              'الإعدادات',
              'المظهر وحجم الخط',
              AppRoutes.settings,
            ),
            item(
              AppSvgIcons.info,
              'عن التطبيق',
              'المصادر والتراخيص والخصوصية',
              AppRoutes.about,
            ),
          ],
        ),
      ],
    );
  }
}
