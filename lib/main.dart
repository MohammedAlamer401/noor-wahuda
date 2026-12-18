import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/theme/app_colors.dart';
import 'core/widgets/app_svg_icon.dart';
import 'features/quran/data/quran_repository.dart';
import 'features/settings/data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // أول إطار يُرسم فورًا؛ التحميل الثقيل يجري بعده (وفكّ JSON في isolate).
  runApp(const _Bootstrap());
}

/// يعرض شعار التطبيق على خلفية الهوية فورًا، ثم يسلّم للتطبيق عند اكتمال
/// تحميل الإعدادات ونص المصحف من الجهاز (دون انتظار الشبكة).
class _Bootstrap extends StatefulWidget {
  const _Bootstrap();

  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  late final Future<(SharedPreferences, QuranRepository)> _ready = _init();

  @override
  void initState() {
    super.initState();
    // خلفية شاشة الإقلاع تُفكّ ترميزها بالتوازي مع تحميل المصحف، فتكون جاهزة
    // عند ظهور الشاشة بدل أن «تقفز» في آخرها.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        precacheImage(const AssetImage('assets/images/splash-bg.jpg'), context);
      }
    });
  }

  Future<(SharedPreferences, QuranRepository)> _init() async {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    return (SharedPreferences.getInstance(), QuranRepository.load()).wait;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _ready,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) {
          return const ColoredBox(
            color: BrandColors.night,
            child: Center(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: AppLogo(size: 118),
              ),
            ),
          );
        }
        return ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(data.$1),
            quranRepositoryProvider.overrideWithValue(data.$2),
          ],
          child: const NoorWahudaApp(),
        );
      },
    );
  }
}
