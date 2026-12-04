// T-392: the streak close job against an encrypted database. Synthetic data.
// Maps to the acceptance criteria: no day twice on a clock or zone change, no
// budget no row, no notification or milestone on a broken run, 35-day bound,
// 7-day recompute, idempotence, excluded rows, set-aside, best only grows.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/streak_days_dao.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_ports.dart'
    show LocalZone;
import 'package:zaghlol/features/streak/data/streak_close_job.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/financial_fixtures.dart';

final Currency egp = Currency.of('EGP');
final Currency usd = Currency.of('USD');

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late int now;
  late int offset;
  late int setAsideMinor;
  late List<int> fired;
  late SettingsRepository settings;
  late StreakDaysDao days;

  StreakCloseJob make({bool enabled = true}) => StreakCloseJob(
    db: db,
    cycles: CycleRepository(db, nowUtcMs: () => now, zone: _Zone(() => offset)),
    settings: settings,
    schedule: () async => PaydaySchedule.single(1),
    setAside: (_) async => {egp: Money(egp, setAsideMinor)},
    // FU-505: the goals repository's live rule, not a copy of its SQL.
    goalTxnIds: () => GoalsRepository(
      db,
      nowMs: () => now,
      newId: () => 'id',
      offsetMinAt: (_) => offset,
    ).countedTxnIds(),
    primary: () async => egp,
    nowMs: () => now,
    zone: _Zone(() => offset),
    enabled: enabled,
    onMilestone: fired.add,
  );

  Future<void> budget(
    int limit, {
    String currency = 'EGP',
    int createdAt = 0,
  }) => db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: 'b$currency',
          currency: currency,
          limitMinor: limit,
          period: 'cycle',
          createdAt: createdAt,
        ),
      );

  Future<void> spend(
    String id,
    int amount,
    int when, {
    String currency = 'EGP',
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          id,
          amountMinor: amount,
          currency: currency,
          occurredAt: when,
        ).copyWith(occurredTzOffsetMin: const Value(120)),
      );

  Future<List<StreakDayRow>> rows([Currency? c]) =>
      days.range(c ?? egp, from: '2000-01-01', to: '2100-01-01');

  Future<Map<String, bool>> kept() async => {
    for (final r in await rows()) r.day: r.kept == 1,
  };

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    days = StreakDaysDao(db);
    now = at(2026, 11, 10); // today Nov 10 local (+120), yesterday Nov 9
    offset = 120;
    setAsideMinor = 0;
    fired = [];
    settings = SettingsRepository(SettingsDao(db), nowMs: () => now);
    await db.into(db.accounts).insert(account('acc1'));
    await CategoriesDao(db).upsertSystem(
      code: 'savings',
      nameAr: 'ادخار',
      nameEn: 'Savings',
      icon: 'savings',
      color: '#60B669',
      bucket: 'savings',
      sort: 13,
    );
  });
  tearDown(() => edb.close());

  test('no budget: no row, no best, nothing fired', () async {
    final r = await make().run();
    expect(await rows(), isEmpty);
    expect(r.daysWritten, 0);
    expect(r.run, 0);
    expect(fired, isEmpty);
  });

  test('a zero budget writes nothing either', () async {
    await budget(0);
    await make().run();
    expect(await rows(), isEmpty);
  });

  test('gate off: nothing is written', () async {
    await budget(300000);
    await make(enabled: false).run();
    expect(await rows(), isEmpty);
  });

  test('verdicts: day over the morning limit breaks, others keep', () async {
    await budget(300000); // Nov: 30 days, limit 10000 on day 1
    await spend('t1', 10000, at(2026, 11, 1)); // exactly at the limit: kept
    await spend('t2', 20000, at(2026, 11, 2)); // over 10344: missed
    final r = await make().run();
    final k = await kept();
    expect(k['2026-11-01'], isTrue);
    expect(k['2026-11-02'], isFalse);
    // Nov 3 limit: (300000 - 30000) / 28 = 9642; no spend: kept.
    expect(k['2026-11-03'], isTrue);
    expect(k.containsKey('2026-11-10'), isFalse); // today is open
    expect(r.run, 7); // Nov 3..9
    final nov3 = (await rows()).firstWhere((x) => x.day == '2026-11-03');
    expect(nov3.limitMinor, 9642);
    expect(nov3.spendMinor, 0);
  });

  test('a limit that reached zero still judges by spend', () async {
    await budget(100000);
    await spend('t1', 200000, at(2026, 11, 1)); // overspent for the cycle
    await spend('t2', 1, at(2026, 11, 5));
    await make().run();
    final k = await kept();
    expect(k['2026-11-02'], isTrue); // limit 0, spend 0
    expect(k['2026-11-05'], isFalse); // limit 0, spend 1
  });

  test('set-aside lowers the morning limit', () async {
    await budget(300000);
    setAsideMinor = 90000;
    await make().run();
    final first = (await rows()).firstWhere((x) => x.day == '2026-11-01');
    expect(first.limitMinor, 7000); // (300000 - 90000) / 30
  });

  test('recurring-matched and goal-assigned rows do not count', () async {
    await budget(300000);
    await spend('rec', 50000, at(2026, 11, 4));
    await spend('goal', 50000, at(2026, 11, 5));
    await spend('plain', 50000, at(2026, 11, 6));
    await db.customStatement(
      'INSERT INTO recurring_items (id, kind, status, name, amount_minor, '
      "currency, cadence, created_at) VALUES ('r1', 'bill', 'active', "
      "'Synthetic bill', 50000, 'EGP', 'monthly', 0)",
    );
    await db.customStatement(
      'INSERT INTO recurring_occurrences (item_id, due_date, txn_id) '
      "VALUES ('r1', '2026-11-04', 'rec')",
    );
    await db.customStatement(
      'INSERT INTO goals (id, name, icon, unit, currency, status, '
      "created_at, updated_at) VALUES ('g1', 'Trip', 'trip', 'money', 'EGP', "
      "'active', 0, 0)",
    );
    await db.customStatement(
      'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, txn_id, '
      "entry_date, created_at) VALUES ('e1', 'g1', 'txn', 50000, 'goal', "
      "'2026-11-05', 0)",
    );
    await db.customStatement(
      'UPDATE transactions SET category_id = ? WHERE id = ?',
      [systemCategoryId('savings'), 'goal'],
    );
    await make().run();
    final k = await kept();
    expect(k['2026-11-04'], isTrue);
    expect(k['2026-11-05'], isTrue);
    expect(k['2026-11-06'], isFalse);
    final rec = (await rows()).firstWhere((x) => x.day == '2026-11-04');
    expect(rec.spendMinor, 0);
  });

  test(
    'FU-505: a goal entry that no longer counts leaves the spend in',
    () async {
      await budget(300000);
      await spend('moved', 50000, at(2026, 11, 5));
      await db.customStatement(
        'INSERT INTO goals (id, name, icon, unit, currency, status, '
        "created_at, updated_at) VALUES ('g1', 'Trip', 'trip', 'money', 'EGP', "
        "'active', 0, 0)",
      );
      await db.customStatement(
        'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, txn_id, '
        "entry_date, created_at) VALUES ('e1', 'g1', 'txn', 50000, 'moved', "
        "'2026-11-05', 0)",
      );
      // Still in Savings: left out.
      await db.customStatement(
        'UPDATE transactions SET category_id = ? WHERE id = ?',
        [systemCategoryId('savings'), 'moved'],
      );
      await make().run();
      expect((await kept())['2026-11-05'], isTrue);
      // Moved back out of Savings: the entry stops counting, so the spend does.
      await db.customStatement(
        'UPDATE transactions SET category_id = NULL WHERE id = ?',
        ['moved'],
      );
      await make().run();
      expect((await kept())['2026-11-05'], isFalse);
    },
  );

  test('days before the first budget do not count', () async {
    await budget(300000, createdAt: at(2026, 11, 6));
    await make().run();
    final ks = (await kept()).keys.toList()..sort();
    expect(ks.first, '2026-11-06');
    expect(ks.last, '2026-11-09');
  });

  test('closing is bounded to 35 days and crosses the cycle change', () async {
    await budget(300000);
    now = at(2026, 12, 20); // yesterday Dec 19
    await make().run();
    final ks = (await kept()).keys.toList()..sort();
    expect(ks.length, 35);
    expect(ks.first, '2026-11-15'); // 19 Dec - 34 days
    expect(ks.last, '2026-12-19');
  });

  test('idempotent: a second run changes nothing', () async {
    await budget(300000);
    await spend('t1', 20000, at(2026, 11, 2));
    final job = make();
    await job.run();
    final before = [
      for (final r in await rows()) (r.day, r.limitMinor, r.spendMinor, r.kept),
    ];
    final r2 = await job.run();
    final after = [
      for (final r in await rows()) (r.day, r.limitMinor, r.spendMinor, r.kept),
    ];
    expect(after, before);
    expect(r2.milestones, isEmpty); // fired once only
    expect(fired, [7]);
  });

  test('a change in the last 7 days is recomputed; older stays', () async {
    await budget(300000);
    final job = make();
    await job.run();
    expect((await kept())['2026-11-08'], isTrue);
    await spend('late', 60000, at(2026, 11, 8)); // captured later
    await spend('old', 50000, at(2026, 11, 2)); // outside the 7-day window
    final r = await job.run();
    final k = await kept();
    expect(k['2026-11-08'], isFalse);
    expect(k['2026-11-02'], isTrue); // not re-checked
    expect(r.run, 1); // only Nov 9 after the broken Nov 8
    // Deleting the late row repairs the day on the next run.
    await db.customStatement(
      "UPDATE transactions SET deleted_at = 1 WHERE id = 'late'",
    );
    await job.run();
    expect((await kept())['2026-11-08'], isTrue);
  });

  test('clock set back: no day written twice, nothing lost', () async {
    await budget(300000, createdAt: at(2026, 11, 3, 0));
    final job = make();
    await job.run();
    final first = await kept();
    now = at(2026, 11, 5); // clock jumps back, yesterday is Nov 4
    await job.run();
    final back = await kept();
    expect(back.keys.toSet().containsAll(first.keys), isTrue);
    expect(back['2026-11-08'], first['2026-11-08']); // future rows untouched
    now = at(2026, 11, 10);
    final r = await job.run();
    final again = await kept();
    expect(again.length, first.length);
    expect(r.run, 7);
    expect(r.best, 7);
  });

  test('time-zone change near midnight never counts a day twice', () async {
    await budget(300000);
    now = at(2026, 11, 10, 1); // 03:00 local in +120: today Nov 10
    final job = make();
    final r1 = await job.run();
    final n1 = (await rows()).length;
    offset = -600; // 15:00 on Nov 9: yesterday is Nov 8
    final r2 = await job.run();
    expect((await rows()).length, n1);
    expect(r2.run, r1.run - 1); // yesterday moved back one day, not forward
    offset = 120;
    final r3 = await job.run();
    expect((await rows()).length, n1);
    expect(r3.run, r1.run);
    expect(r3.best, r1.best);
  });

  test('milestones fire once per run; a broken run fires nothing', () async {
    await budget(300000, createdAt: at(2026, 11, 3, 0));
    final job = make();
    await job.run();
    expect(fired, [7]);
    expect(
      (await db.select(db.firedAlerts).get()).single.kind,
      streakMilestoneKind,
    );
    now = at(2026, 11, 17); // Nov 3..16 kept: 14 days
    final r = await job.run();
    expect(r.run, 14);
    expect(r.milestones, [14]);
    expect(fired, [7, 14]);
    // A broken run: no extra alert row, no callback.
    await spend('boom', 400000, at(2026, 11, 20));
    now = at(2026, 11, 21);
    final broken = await job.run();
    expect(broken.run, 0);
    expect(broken.milestones, isEmpty);
    expect(fired, [7, 14]);
    expect((await db.select(db.firedAlerts).get()).length, 2);
  });

  test('a broken run alone never writes a fired alert', () async {
    await budget(300000);
    for (var d = 1; d <= 9; d++) {
      await spend('s$d', 400000, at(2026, 11, d));
    }
    final r = await make().run();
    expect(r.run, 0);
    expect(fired, isEmpty);
    expect(await db.select(db.firedAlerts).get(), isEmpty);
  });

  test('best only grows', () async {
    await budget(300000, createdAt: at(2026, 11, 3, 0));
    await settings.set(Settings.streakBest, 50);
    final r = await make().run();
    expect(r.run, 7);
    expect(r.best, 50);
    expect(await settings.get(Settings.streakBest), 50);
    final job = make();
    now = at(2026, 12, 15);
    await spend('x', 400000, at(2026, 12, 1));
    final r2 = await job.run();
    expect(r2.best, 50);
  });

  test('best follows a longer run', () async {
    await budget(300000, createdAt: at(2026, 11, 3, 0));
    final r = await make().run();
    expect(r.best, 7);
    expect(await settings.get(Settings.streakBest), 7);
  });

  test('money per currency: a second budget writes its own rows', () async {
    await budget(300000);
    await budget(1000, currency: 'USD');
    await spend('u1', 5000, at(2026, 11, 2), currency: 'USD');
    await make().run();
    final usdRows = await rows(usd);
    expect(usdRows, isNotEmpty);
    expect(usdRows.every((r) => r.currency == 'USD'), isTrue);
    expect(usdRows.firstWhere((r) => r.day == '2026-11-02').kept, 0);
    expect((await rows(egp)).firstWhere((r) => r.day == '2026-11-02').kept, 1);
  });

  test('two overlapping runs are serialised and agree', () async {
    await budget(300000, createdAt: at(2026, 11, 3, 0));
    final job = make();
    final results = await Future.wait([job.run(), job.run()]);
    expect(results[0].run, results[1].run);
    expect(fired, [7]);
    expect((await rows()).length, 7); // Nov 3..9
  });

  test(
    'a closed day keeps its stored limit; spend and kept still update',
    () async {
      await budget(300000, createdAt: at(2026, 11, 3, 0));
      await make().run();
      final before = {for (final r in await rows()) r.day: r};
      final d = before['2026-11-09']!;
      expect(d.kept, 1);
      // Budget shrinks and a goal set-aside appears after the day closed.
      await (db.update(db.budgets))
          .write(const BudgetsCompanion(limitMinor: Value(1000)));
      setAsideMinor = 200000;
      await spend('late', 3000, at(2026, 11, 9, 12));
      await make().run();
      final after = {for (final r in await rows()) r.day: r};
      for (final k in before.keys) {
        expect(after[k]!.limitMinor, before[k]!.limitMinor, reason: k);
      }
      expect(after['2026-11-09']!.spendMinor, 3000);
      expect(after['2026-11-09']!.kept, 1); // 3000 < stored limit
    },
  );
}

class _Zone implements LocalZone {
  _Zone(this._offset);
  final int Function() _offset;

  @override
  int offsetAtInstant(int utcMs) => _offset();

  @override
  int offsetAtWallClock(DateTime wallClock) => _offset();
}
