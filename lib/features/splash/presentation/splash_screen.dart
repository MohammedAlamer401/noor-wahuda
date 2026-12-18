import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../../core/widgets/theme_color_sync.dart';

/// شاشة الإقلاع المبنية من التصميم المعتمد. لا توجد خطوة تسجيل دخول:
/// عند اكتمال التحميل ينتقل المستخدم مباشرة إلى الرئيسية، وللمستخدم أن يتخطاها بلمسة.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// مدة شريط التحميل، ثم 250ms قبل الانتقال.
  static const duration = Duration(milliseconds: 1500);
  static const handoff = Duration(milliseconds: 250);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _progress =
        AnimationController(vsync: this, duration: SplashScreen.duration)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) {
              Future<void>.delayed(SplashScreen.handoff, _go);
            }
          })
          ..forward();
  }

  void _go() {
    if (_left || !mounted) return;
    _left = true;
    context.go(AppRoutes.home);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const onNight = Colors.white;
    return ThemeColorSync(
      color: BrandColors.night,
      child: Scaffold(
        backgroundColor: BrandColors.night,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _go,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // الصورة الأصلية منخفضة الدقة (456px)؛ التمويه الناعم يجعلها خلفية جوّية
              // متعمَّدة بدل صورة مُشوَّهة، والتكبير 1.12 يُخفي حوافها المستديرة.
              // تظهر بتلاشٍ حتى لا «تقفز» فجأة بعد فك ترميزها.
              ClipRect(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 7,
                    sigmaY: 7,
                    tileMode: TileMode.clamp,
                  ),
                  child: Transform.scale(
                    scale: 1.12,
                    child: Image.asset(
                      'assets/images/splash-bg.jpg',
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.high,
                      frameBuilder: (context, child, frame, sync) =>
                          AnimatedOpacity(
                            opacity: frame == null && !sync ? 0 : 1,
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeOut,
                            child: child,
                          ),
                    ),
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      BrandColors.night.withValues(alpha: .45),
                      BrandColors.night.withValues(alpha: .15),
                      BrandColors.night.withValues(alpha: .25),
                      BrandColors.night.withValues(alpha: .75),
                    ],
                    stops: const [0, .3, .65, 1],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 22),
                    const AppLogo(size: 118),
                    const SizedBox(height: 14),
                    Text(
                      kAppName,
                      style:
                          AppTextStyles.style(
                            44,
                            FontWeight.w800,
                            color: onNight,
                            height: 1.3,
                          ).copyWith(
                            shadows: const [
                              Shadow(blurRadius: 18, color: Colors.black54),
                            ],
                          ),
                    ),
                    Text(
                      'القرآن الكريم',
                      style: AppTextStyles.style(
                        20,
                        FontWeight.w600,
                        color: BrandColors.goldSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'نورٌ لقلبك .. وهدىً في حياتك',
                      style: AppTextStyles.style(
                        16,
                        FontWeight.w500,
                        color: onNight.withValues(alpha: .92),
                      ),
                    ),
                    const Spacer(flex: 60),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 52),
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (_, _) {
                          final v = Curves.easeOut.transform(_progress.value);
                          return Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: v,
                                  minHeight: 6,
                                  backgroundColor: onNight.withValues(
                                    alpha: .18,
                                  ),
                                  valueColor: const AlwaysStoppedAnimation(
                                    Color(0xFF4FD8A8),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${(v * 100).round()}%',
                                style: AppTextStyles.tabular(
                                  AppTextStyles.style(
                                    14,
                                    FontWeight.w500,
                                    color: onNight.withValues(alpha: .8),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
