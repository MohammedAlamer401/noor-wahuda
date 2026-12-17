import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/about/presentation/about_screen.dart';

void main() {
  test('kAppVersion matches pubspec.yaml', () {
    final line = File(
      'pubspec.yaml',
    ).readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(
      line.substring('version:'.length).trim().split('+').first,
      kAppVersion,
    );
  });
}
