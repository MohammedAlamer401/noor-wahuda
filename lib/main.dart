import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/quran/data/quran_repository.dart';
import 'features/settings/data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  // Local-first: كل ما يلزم للقراءة يُحمَّل من الجهاز، دون انتظار الشبكة.
  final (prefs, quran) = await (
    SharedPreferences.getInstance(),
    QuranRepository.load(),
  ).wait;
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        quranRepositoryProvider.overrideWithValue(quran),
      ],
      child: const NoorWahudaApp(),
    ),
  );
}
