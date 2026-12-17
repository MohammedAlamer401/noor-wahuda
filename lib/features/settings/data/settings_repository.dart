import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// تُهيَّأ في `main` عبر `overrideWithValue` (نفس نمط «مواعيدي»).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  ),
);

const double kMinFontSize = 18;
const double kMaxFontSize = 44;
const double kDefaultFontSize = 26;

/// تفضيلات التطبيق المحفوظة محلياً.
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.fontSize = kDefaultFontSize,
    this.reciterId = 'husary',
  });

  final ThemeMode themeMode;

  /// حجم خط القرآن في شاشة القراءة.
  final double fontSize;
  final String reciterId;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? fontSize,
    String? reciterId,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    fontSize: fontSize ?? this.fontSize,
    reciterId: reciterId ?? this.reciterId,
  );
}

String themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'حسب النظام',
  ThemeMode.light => 'فاتح',
  ThemeMode.dark => 'داكن',
};

class SettingsController extends Notifier<AppSettings> {
  static const _kTheme = 'theme_mode';
  static const _kFontSize = 'font_size';
  static const _kReciter = 'reciter_id';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final theme = prefs.getString(_kTheme);
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == theme,
        orElse: () => ThemeMode.system,
      ),
      fontSize: (prefs.getDouble(_kFontSize) ?? kDefaultFontSize).clamp(
        kMinFontSize,
        kMaxFontSize,
      ),
      reciterId: prefs.getString(_kReciter) ?? 'husary',
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_kTheme, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setFontSize(double size) async {
    final value = size.clamp(kMinFontSize, kMaxFontSize);
    await _prefs.setDouble(_kFontSize, value);
    state = state.copyWith(fontSize: value);
  }

  Future<void> setReciter(String id) async {
    await _prefs.setString(_kReciter, id);
    state = state.copyWith(reciterId: id);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
