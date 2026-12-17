import 'package:flutter_test/flutter_test.dart';
import 'package:noor_wahuda/features/quran/domain/surah_meta.dart';
import 'package:noor_wahuda/features/khatma/domain/khatma_plan.dart';

void main() {
  final day0 = DateTime(2026, 1, 1, 9);

  test('30-day plan = 21 pages/day (604/30 rounded up)', () {
    final p = KhatmaPlan.create(days: 30, now: day0);
    expect(p.dailyPages, 21);
    expect(p.targetToday(day0), 21);
    expect(p.progress, 0);
  });

  test('adding pages updates progress and today counters', () {
    var p = KhatmaPlan.create(days: 30, now: day0);
    p = p.addPages(10, day0);
    expect(p.pagesRead, 10);
    expect(p.pagesToday(day0), 10);
    expect(p.remainingToday(day0), 11);
    p = p.addPages(-3, day0);
    expect(p.pagesRead, 7);
  });

  test('pages never exceed the mushaf or go below zero', () {
    var p = KhatmaPlan.create(days: 30, now: day0);
    p = p.addPages(-5, day0);
    expect(p.pagesRead, 0);
    p = p.addPages(9999, day0);
    expect(p.pagesRead, kTotalPages);
    expect(p.isComplete, isTrue);
  });

  test('a missed day re-balances the target over the days left', () {
    var p = KhatmaPlan.create(days: 30, now: day0);
    final day2 = day0.add(const Duration(days: 1));
    expect(p.isBehind(day2), isTrue);
    // 604 pages over 29 remaining days → 21 (ceil 20.83)
    expect(p.daysLeft(day2), 29);
    expect(p.targetToday(day2), 21);
  });

  test('today counter rolls over on a new day', () {
    var p = KhatmaPlan.create(days: 30, now: day0).addPages(5, day0);
    final next = day0.add(const Duration(days: 1));
    expect(p.pagesToday(next), 0);
    p = p.addPages(2, next);
    expect(p.pagesRead, 7);
    expect(p.pagesToday(next), 2);
  });

  test('serialisation round-trips', () {
    final p = KhatmaPlan.create(days: 60, now: day0).addPages(12, day0);
    final q = KhatmaPlan.fromMap(Map<String, dynamic>.from(p.toMap()))!;
    expect(q.days, 60);
    expect(q.pagesRead, 12);
    expect(q.todayPages, 12);
  });
}
