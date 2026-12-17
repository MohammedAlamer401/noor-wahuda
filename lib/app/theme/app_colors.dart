import 'package:flutter/material.dart';

/// ألوان الهوية الثابتة — مأخوذة من تصميم «نور وهدى» (أخضر وذهبي).
abstract final class BrandColors {
  static const primary = Color(0xFF0B6B54);
  static const primaryDark = Color(0xFF0B4F40);
  static const gold = Color(0xFFC9A24B);
  static const goldSoft = Color(0xFFE8C875);
  static const night = Color(0xFF0A1A2A);
}

/// رموز الألوان (Tokens) للوضعين الفاتح والداكن.
///
/// تُقرأ من الثيم عبر `context.palette` حتى تتبدل مع مظهر التطبيق.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primarySoft,
    required this.accent,
    required this.accentSoft,
    required this.onAccentSoft,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.error,
    required this.errorSoft,
  });

  final Color primary;
  final Color primaryDark;
  final Color primarySoft;

  /// الذهبي: لتمييز الإنجاز اليومي والآية الحالية والعناصر الثانوية.
  final Color accent;
  final Color accentSoft;
  final Color onAccentSoft;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color error;
  final Color errorSoft;

  static const light = AppPalette(
    primary: BrandColors.primary,
    primaryDark: BrandColors.primaryDark,
    primarySoft: Color(0xFFE3F1EC),
    accent: BrandColors.gold,
    accentSoft: Color(0xFFF7EDCF),
    onAccentSoft: Color(0xFF4A3608),
    background: Color(0xFFF7FAF8),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEDF4F0),
    textPrimary: Color(0xFF14201C),
    textSecondary: Color(0xFF55655F),
    border: Color(0xFFDCE6E0),
    success: Color(0xFF16845B),
    successSoft: Color(0xFFE3F3EC),
    warning: Color(0xFF9A6B14),
    warningSoft: Color(0xFFFBEFE0),
    error: Color(0xFFC63D4F),
    errorSoft: Color(0xFFFBE7EA),
  );

  static const dark = AppPalette(
    primary: Color(0xFF8FDCC0),
    primaryDark: Color(0xFFC9F0E1),
    primarySoft: Color(0xFF123A30),
    accent: BrandColors.goldSoft,
    accentSoft: Color(0xFF3A2F12),
    onAccentSoft: Color(0xFFF7EDCF),
    background: Color(0xFF0E1512),
    surface: Color(0xFF14201C),
    surfaceMuted: Color(0xFF1B2A25),
    textPrimary: Color(0xFFE3EBE7),
    textSecondary: Color(0xFF9DB0A7),
    border: Color(0xFF2A3B34),
    success: Color(0xFF4CC495),
    successSoft: Color(0xFF15372B),
    warning: Color(0xFFE7A659),
    warningSoft: Color(0xFF3A2A16),
    error: Color(0xFFF07A8A),
    errorSoft: Color(0xFF3D1C23),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      primary: l(primary, other.primary),
      primaryDark: l(primaryDark, other.primaryDark),
      primarySoft: l(primarySoft, other.primarySoft),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccentSoft: l(onAccentSoft, other.onAccentSoft),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      border: l(border, other.border),
      success: l(success, other.success),
      successSoft: l(successSoft, other.successSoft),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      error: l(error, other.error),
      errorSoft: l(errorSoft, other.errorSoft),
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
