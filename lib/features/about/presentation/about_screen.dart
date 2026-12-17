import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_svg_icon.dart';

/// رقم الإصدار؛ يطابق `version:` في pubspec.yaml (يتحقق منه اختبار).
const String kAppVersion = '1.0.0';

const String kPrivacyUrl =
    'https://mohammedalamer401.github.io/noor-wahuda/privacy.html';

class _Source {
  const _Source(this.title, this.detail, this.url);

  final String title;
  final String detail;
  final String url;
}

const _sources = [
  _Source(
    'نص القرآن الكريم',
    'مشروع تنزيل — الرسم العثماني v1.1، رخصة CC BY 3.0 (النص دون تغيير).',
    'https://tanzil.net',
  ),
  _Source(
    'التفسير الميسر وتفسير الجلالين',
    'النصوص من مشروع تنزيل، للاستخدام غير التجاري.',
    'https://tanzil.net/trans/',
  ),
  _Source(
    'الأذكار',
    'حصن المسلم — سعيد بن علي بن وهف القحطاني (النص عبر مستودع rn0x/Adhkar-json).',
    'https://github.com/rn0x/Adhkar-json',
  ),
  _Source(
    'التلاوة الصوتية',
    'ملفات السور الكاملة من quranicaudio.com (بثّ مباشر ويحتاج إنترنت)، وتوقيت الآيات من Quran.com وmp3quran.net.',
    'https://quranicaudio.com',
  ),
  _Source(
    'الخطوط',
    'Amiri Quran وCairo — رخصة SIL OFL 1.1.',
    'https://openfontlicense.org',
  ),
];

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void open(String url) =>
        launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          const Center(child: AppLogo(size: 84)),
          const SizedBox(height: 12),
          Center(
            child: Text(
              kAppName,
              style: context.text.screenTitle.copyWith(fontSize: 24),
            ),
          ),
          Center(
            child: Text(
              'القرآن الكريم • الإصدار $kAppVersion',
              style: context.text.caption,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: Icon(
                Icons.lock_outline_rounded,
                color: context.palette.primary,
              ),
              title: const Text('خصوصيتك'),
              subtitle: const Text(
                'لا حساب ولا تسجيل دخول ولا تتبّع. كل ما تحفظه (العلامات، الختمة، الحفظ) يبقى على جهازك.',
              ),
              trailing: const Icon(Icons.open_in_new_rounded, size: 20),
              onTap: () => open(kPrivacyUrl),
            ),
          ),
          const SizedBox(height: 16),
          Text('المصادر والتراخيص', style: context.text.cardTitle),
          const SizedBox(height: 8),
          for (final s in _sources) ...[
            Card(
              child: ListTile(
                title: Text(s.title),
                subtitle: Text(s.detail),
                trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                onTap: () => open(s.url),
              ),
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 10),
          Text(
            'التطبيق أداة مساعدة ولا يغني عن المصحف المطبوع المعتمد. إن وجدت خطأً في أي نص فنرجو إبلاغنا عبر صفحة المشكلات في GitHub.',
            style: context.text.caption,
          ),
        ],
      ),
    );
  }
}
