import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/adhkar/application/dhikr_counts_controller.dart';
import 'package:noor_wahuda/features/settings/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('counts increment, reset, and clear on a new day', () async {
    final today = DateTime.now();
    final key = '${today.year}-${today.month}-${today.day}';
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer make() {
      final c = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c.dispose);
      return c;
    }

    final c = make();
    final n = c.read(dhikrCountsProvider.notifier);
    await n.increment('g1');
    await n.increment('g1');
    expect(c.read(dhikrCountsProvider)['g1'], 2);
    await n.reset('g1');
    expect(c.read(dhikrCountsProvider)['g1'], isNull);

    await n.increment('g2');
    expect(
      make().read(dhikrCountsProvider)['g2'],
      1,
      reason: 'same day keeps the count',
    );

    await prefs.setString('dhikr_day', 'yesterday');
    expect(make().read(dhikrCountsProvider), isEmpty, reason: 'new day resets');
    expect(prefs.getString('dhikr_day'), key);
  });
}
