import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/core/widgets/app_svg_icon.dart';

void main() {
  test('every declared SVG icon exists on disk and is a valid 64x64 svg', () {
    for (final path in AppSvgIcons.all) {
      final f = File(path);
      expect(f.existsSync(), isTrue, reason: path);
      final text = f.readAsStringSync();
      expect(text, contains('viewBox="0 0 64 64"'), reason: path);
      expect(text.trimRight().endsWith('</svg>'), isTrue, reason: path);
    }
  });
}
