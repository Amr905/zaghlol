// T-388 AC2: the forecast read model < 50 ms with 50k transactions, on an
// encrypted database in drift's background isolate (the app's executor, so
// the UI isolate is not used for the reads). Tagged `benchmark`. Cold run
// (new repositories, empty memo) 7 times after a warm-up; the gate is the
// 6th fastest, which ignores one stray GC pause but not a slow query.
// Synthetic data; the output carries numbers only.
@Tags(['benchmark'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/forecast/data/forecast_repository.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

const int _budgetMs = 50;

void main() {
  test('AC2: forecast < 50 ms on 50k transactions', () async {
    final edb = await EncryptedDb.open();
    addTearDown(edb.close);
    final db = edb.db;
    for (final id in ['acc1', 'acc2', 'acc3']) {
      await db
          .into(db.accounts)
          .insert(
            account(id, kind: 'account', last4: '${1000 + id.hashCode % 8000}'),
          );
    }
    // A cash account too: it switches the cash pool on in the queries.
    await db
        .into(db.accounts)
        .insert(account('cash1', kind: 'cash', last4: null, defaultCash: true));
    // 2025-01-01 .. 2026-12-31: 50k rows.
    final start = DateTime.utc(2025, 1, 1).millisecondsSinceEpoch;
    var seed = 12345;
    int next(int n) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed % n;
    }

    await db.transaction(() async {
      for (var chunk = 0; chunk < 50; chunk++) {
        await db.batch((b) {
          for (var i = chunk * 1000; i < (chunk + 1) * 1000; i++) {
            b.customStatement(
              'INSERT INTO transactions (id, account_id, source, direction, '
              'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
              'is_internal, category_source, created_at, updated_at) '
              "VALUES (?, ?, 'sms', ?, ?, 'EGP', ?, 120, 0, 'none', 0, 0)",
              [
                't$i',
                'acc${1 + next(3)}',
                i % 10 == 0 ? 'income' : 'expense',
                1000 + next(500000),
                start + next(730) * 86400000 + next(86400000),
              ],
            );
          }
        });
      }
    });
    for (var i = 0; i < 30; i++) {
      await db.customStatement(
        'INSERT INTO recurring_items (id, kind, status, name, amount_minor, '
        "currency, cadence, next_due_date, created_at) VALUES (?, 'bill', "
        "'active', 'Item', 5000, 'EGP', 'monthly', '2026-11-18', 0)",
        ['r$i'],
      );
    }
    final nowMs = DateTime.utc(2026, 11, 10, 10).millisecondsSinceEpoch;
    for (final id in ['acc1', 'acc2', 'acc3']) {
      await db.customStatement(
        'INSERT INTO account_balances (account_id, currency, balance_minor, '
        "as_of) VALUES (?, 'EGP', 100000, ?)",
        [id, nowMs],
      );
    }
    final schedule = PaydaySchedule.single(25);
    final today = CivilDate(2026, 11, 10);

    Future<int> once() async {
      final repo = ForecastRepository(
        db: db,
        charts: ChartRepository(db),
        cycles: CycleRepository(
          db,
          nowUtcMs: () => nowMs,
          zone: const FixedLocalZone(120),
        ),
        salaryPlan: () async => null,
        expectedSalary: (_) async => null,
        payouts: (_, _) async => const [],
        nowUtcMs: () => nowMs,
      );
      final sw = Stopwatch()..start();
      final view = await repo.load(
        currency: Currency.of('EGP'),
        today: today,
        schedule: schedule,
        setAside: Money.zero(Currency.of('EGP')),
        warnBelow: Money.zero(Currency.of('EGP')),
      );
      sw.stop();
      expect(view, isA<ForecastReady>());
      return sw.elapsedMilliseconds;
    }

    await once();
    final times = [for (var i = 0; i < 7; i++) await once()]..sort();
    // ignore: avoid_print
    print('forecast ms: $times');
    expect(times[5], lessThan(_budgetMs));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
