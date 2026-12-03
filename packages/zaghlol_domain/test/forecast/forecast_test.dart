import 'dart:math';

import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
final today = CivilDate(2026, 1, 30);

Money m(int v, [Currency? c]) => Money(c ?? egp, v);
ForecastItem item(String id, int offset, int v, {bool est = false}) =>
    ForecastItem(
      id: id,
      date: today.plusDays(offset),
      amount: m(v),
      estimated: est,
    );

ForecastResult run({
  int start = 1000,
  int days = 5,
  List<ForecastItem> dues = const [],
  List<ForecastItem> incomes = const [],
  int setAside = 0,
  int everyday = 0,
  int warn = 0,
}) => buildForecast(
  start: m(start),
  today: today,
  lastDay: today.plusDays(days - 1),
  dues: dues,
  incomes: incomes,
  setAside: m(setAside),
  everydayPerDay: m(everyday),
  warnBelow: m(warn),
  everydayIsEstimate: false,
);

void main() {
  test('empty inputs give a flat series', () {
    final r = run();
    expect(r.days.length, 5);
    expect(r.days.every((d) => d.left == m(1000)), isTrue);
    expect(r.belowThreshold, isFalse);
    expect(r.tightest.date, today);
  });

  test('day 0 takes set-aside and its items but no everyday spend', () {
    final r = run(
      setAside: 100,
      everyday: 10,
      dues: [item('a', 0, 50)],
      incomes: [item('i', 0, 20)],
    );
    expect(r.days[0].left, m(1000 - 100 - 50 + 20));
    expect(r.days[1].left, m(870 - 10));
  });

  test('month boundary and leap day horizon', () {
    final r = run(days: 3, dues: [item('a', 2, 10)]);
    expect(r.days.map((d) => d.date.toString()).toList(), [
      '2026-01-30',
      '2026-01-31',
      '2026-02-01',
    ]);
    expect(r.days[2].left, m(990));
  });

  test('a due is never counted twice; items outside window ignored', () {
    final r = run(
      dues: [
        item('a', 1, 40),
        item('a', 1, 40),
        item('b', -1, 500),
        item('c', 9, 500),
      ],
    );
    expect(r.days.last.left, m(960));
    expect(r.dueItems.length, 1);
  });

  test('tightest is earliest on tie; below threshold is strict', () {
    final r = run(
      start: 100,
      dues: [item('a', 1, 100), item('b', 3, 0)],
      incomes: [item('i', 2, 100)],
      warn: 0,
    );
    expect(r.tightest.date, today.plusDays(1));
    expect(r.tightest.left, m(0));
    expect(r.belowThreshold, isFalse);
    final r2 = run(start: 100, dues: [item('a', 1, 101)]);
    expect(r2.belowThreshold, isTrue);
  });

  test('negative start and estimate flags', () {
    final r = run(start: -5, dues: [item('a', 2, 1, est: true)]);
    expect(r.days[0].left, m(-5));
    expect(r.days[2].hasEstimate, isTrue);
    expect(r.days[1].hasEstimate, isFalse);
  });

  test('mixed currencies throw', () {
    expect(
      () => run(
        dues: [ForecastItem(id: 'x', date: today, amount: m(1, usd))],
      ),
      throwsA(isA<CurrencyMismatch>()),
    );
    expect(
      () => buildForecast(
        start: m(1),
        today: today,
        lastDay: today,
        dues: const [],
        incomes: const [],
        setAside: m(0, usd),
        everydayPerDay: m(0),
        warnBelow: m(0),
      ),
      throwsA(isA<CurrencyMismatch>()),
    );
  });

  test('horizon and negative amounts are rejected', () {
    expect(() => run(days: 36), throwsArgumentError);
    expect(() => run(days: 35), returnsNormally);
    expect(() => run(days: 0), throwsArgumentError);
    expect(() => run(everyday: -1), throwsArgumentError);
    expect(() => run(dues: [item('a', 0, -1)]), throwsArgumentError);
  });

  test('property: series equals brute-force day loop', () {
    final rnd = Random(383);
    for (var n = 0; n < 300; n++) {
      final len = 1 + rnd.nextInt(35);
      final start = rnd.nextInt(200000) - 50000;
      final setAside = rnd.nextInt(5000);
      final everyday = rnd.nextInt(3000);
      final dues = [
        for (var k = 0; k < rnd.nextInt(12); k++)
          item('d${rnd.nextInt(8)}', rnd.nextInt(45) - 5, rnd.nextInt(9000)),
      ];
      final incomes = [
        for (var k = 0; k < rnd.nextInt(4); k++)
          item('i$k', rnd.nextInt(45) - 5, rnd.nextInt(90000)),
      ];
      final r = run(
        start: start,
        days: len,
        dues: dues,
        incomes: incomes,
        setAside: setAside,
        everyday: everyday,
      );
      // Brute force on plain ints.
      // First in-window item per id, in input order.
      List<ForecastItem> firsts(List<ForecastItem> xs) {
        final seen = <String>{};
        return [
          for (final x in xs)
            if (x.date >= today &&
                x.date <= today.plusDays(len - 1) &&
                seen.add(x.id))
              x,
        ];
      }

      final fd = firsts(dues);
      final fi = firsts(incomes);
      var left = start;
      var minLeft = 1 << 60;
      var minDay = 0;
      for (var i = 0; i < len; i++) {
        left -= i == 0 ? setAside : everyday;
        for (final d in fd) {
          if (d.date == today.plusDays(i)) left -= d.amount.minor;
        }
        for (final d in fi) {
          if (d.date == today.plusDays(i)) left += d.amount.minor;
        }
        expect(r.days[i].left.minor, left, reason: 'run $n day $i');
        if (left < minLeft) {
          minLeft = left;
          minDay = i;
        }
      }
      expect(r.tightest.date, today.plusDays(minDay));
      expect(r.tightest.left.minor, minLeft);
    }
  });
}
