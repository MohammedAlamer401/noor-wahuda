import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/adhkar/data/adhkar_repository.dart';

void main() {
  final repo = AdhkarRepository.parse(
    File('assets/data/adhkar.json').readAsStringSync(),
  );

  test('dataset is complete and well-formed', () {
    expect(repo.categories.length, 132);
    expect(repo.categories.fold<int>(0, (n, c) => n + c.items.length), 267);
    for (final c in repo.categories) {
      expect(c.items, isNotEmpty, reason: c.name);
      for (final d in c.items) {
        expect(d.text.trim(), isNotEmpty);
        expect(d.count, inInclusiveRange(1, 1000));
      }
    }
    expect(repo.categories.map((c) => c.id).toSet().length, 132);
  });

  test('lookup and search', () {
    expect(repo.byId(1)!.name, 'أذكار الصباح والمساء');
    expect(repo.search('الصباح').any((c) => c.id == 1), isTrue);
    expect(repo.search('النوم').length, greaterThanOrEqualTo(2));
    expect(repo.search('   ').length, repo.categories.length);
  });
}
