import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container(Map<String, Object> initial) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('defaults', () async {
    final s = (await _container({})).read(settingsProvider);
    expect(s.themeMode, ThemeMode.system);
    expect(s.fontSize, kDefaultFontSize);
    expect(s.reciterId, 'husary');
  });

  test('values persist and are restored', () async {
    final c = await _container({});
    final n = c.read(settingsProvider.notifier);
    await n.setThemeMode(ThemeMode.dark);
    await n.setFontSize(32);
    await n.setReciter('afasy');

    final prefs = c.read(sharedPreferencesProvider);
    final c2 = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c2.dispose);
    final s = c2.read(settingsProvider);
    expect(s.themeMode, ThemeMode.dark);
    expect(s.fontSize, 32);
    expect(s.reciterId, 'afasy');
  });

  test('font size is clamped to the allowed range', () async {
    final c = await _container({'font_size': 999.0});
    expect(c.read(settingsProvider).fontSize, kMaxFontSize);
    await c.read(settingsProvider.notifier).setFontSize(1);
    expect(c.read(settingsProvider).fontSize, kMinFontSize);
  });
}
