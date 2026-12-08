// T-433: synthetic data for the explorer's `plan` slice (Plan ahead + Charts
// plus screens): a seven-month history relative to today, budgets, bills (one
// overdue), fee rows, savings transfers, goals, a streak and recaps. Written
// into the real encrypted database through raw SQL and the app's own goals,
// streak and recap jobs. Everything is invented; amounts are integer minor
// units; nothing leaves the phone.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/recap/data/recap_providers.dart';
import 'package:zaghlol/features/streak/data/streak_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

/// What [seedPlanStory] wrote, for the report.
final class PlanSeedResult {
  const PlanSeedResult({
    required this.transactions,
    required this.goalIds,
    required this.streakRows,
    required this.recapPeriods,
  });
  final int transactions;
  final Map<String, String> goalIds;
  final int streakRows;
  final List<String> recapPeriods;
}

int _ms(CivilDate d, [int hour = 10]) =>
    DateTime.utc(d.year, d.month, d.day, hour).millisecondsSinceEpoch;

String _iso(CivilDate d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

void _stage(String s) {
  // ignore: avoid_print
  print('EXPLORER_PLAN_STAGE $s ${DateTime.now().toIso8601String()}');
}

String _sys(String code) => 'sys:$code';

Future<PlanSeedResult> seedPlanStory(
  ProviderContainer c, {
  DateTime? now,
}) async {
  final n0 = now ?? DateTime.now();
  final today = CivilDate(n0.year, n0.month, n0.day);
  final db = await c.read(appDatabaseProvider.future);
  final created = _ms(today.plusDays(-230));

  Future<void> account(
    String id,
    String kind,
    String label, {
    String? inst,
    String? last4,
    String currency = 'EGP',
    bool cash = false,
  }) => db.customStatement(
    'INSERT INTO accounts (id, institution_code, kind, label, last4, '
    'default_currency, is_hidden, is_default_cash, created_at, updated_at) '
    'VALUES (?, ?, ?, ?, ?, ?, 0, ?, ?, ?)',
    [id, inst, kind, label, last4, currency, cash ? 1 : 0, created, created],
  );
  await account('p-nbe', 'debit', 'NBE Visa', inst: 'nbe', last4: '4567');
  await account('p-cib', 'credit', 'CIB Platinum', inst: 'cib', last4: '8812');
  await account('p-cash', 'cash', 'Cash', cash: true);
  await account(
    'p-usd',
    'account',
    'USD account',
    inst: 'hsbc',
    last4: '7710',
    currency: 'USD',
  );
  await db.customStatement(
    'INSERT INTO account_balances (account_id, currency, balance_minor, '
    "as_of) VALUES ('p-nbe', 'EGP', 2450000, ?)",
    [_ms(today, 8)],
  );

  Future<void> budget(String id, String? cat, int minor) => db.customStatement(
    'INSERT INTO budgets (id, category_id, currency, limit_minor, period, '
    "created_at) VALUES (?, ?, 'EGP', ?, 'cycle', ?)",
    [id, cat, minor, created],
  );
  await budget('p-b-all', null, 2000000);
  await budget('p-b-din', _sys('dining'), 300000);
  await budget('p-b-gro', _sys('groceries'), 500000);
  await budget('p-b-tra', _sys('transport'), 150000);

  var n = 0;
  Future<void> txn(
    String account,
    String direction,
    int minor,
    CivilDate day, {
    String currency = 'EGP',
    String? category,
    String? merchant,
    String? feeType,
  }) async {
    final id = 'px${(n++).toString().padLeft(4, '0')}';
    await db.customStatement(
      'INSERT INTO transactions (id, account_id, source, direction, '
      'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
      'merchant_raw, merchant_norm, category_id, is_internal, '
      'category_source, fee_type, created_at, updated_at) '
      "VALUES (?, ?, 'manual', ?, ?, ?, ?, 120, ?, ?, ?, 0, ?, ?, ?, ?)",
      [
        id,
        account,
        direction,
        minor,
        currency,
        _ms(day),
        merchant,
        merchant?.toLowerCase(),
        category,
        category == null ? 'none' : 'user',
        feeType,
        _ms(day),
        _ms(day),
      ],
    );
  }

  _stage('history');
  await db.transaction(() async {
    final start = today.plusDays(-210);
    for (var d = start; d <= today; d = d.plusDays(1)) {
      final k = d.epochDay;
      if (d.day == 25) {
        await txn(
          'p-nbe',
          'income',
          3000000,
          d,
          category: _sys('income'),
          merchant: 'Salary ACME',
        );
      }
      if (k % 3 == 0) {
        await txn(
          'p-nbe',
          'expense',
          35000 + (k % 5) * 4000,
          d,
          category: _sys('groceries'),
          merchant: k % 2 == 0 ? 'Carrefour' : 'Spinneys',
        );
      }
      if (k % 4 == 0) {
        await txn(
          'p-cib',
          'expense',
          18000 + (k % 3) * 3000,
          d,
          category: _sys('dining'),
          merchant: 'Talabat',
        );
      }
      if (k % 2 == 0) {
        await txn(
          'p-nbe',
          'expense',
          7500,
          d,
          category: _sys('transport'),
          merchant: 'Uber',
        );
      }
      if (k % 10 == 0) {
        await txn(
          'p-cib',
          'expense',
          90000,
          d,
          category: _sys('shopping'),
          merchant: 'Zara',
        );
      }
      if (d.day == 3) {
        await txn(
          'p-nbe',
          'expense',
          65000,
          d,
          category: _sys('bills'),
          merchant: 'WE Internet',
        );
      }
    }
  });
  _stage('history done');
  // USD rows (never summed with EGP).
  await txn(
    'p-usd',
    'expense',
    1299,
    today.plusDays(-8),
    currency: 'USD',
    category: _sys('subscriptions'),
    merchant: 'Spotify',
  );
  await txn(
    'p-usd',
    'expense',
    4500,
    today.plusDays(-3),
    currency: 'USD',
    category: _sys('shopping'),
    merchant: 'Amazon US',
  );
  // Fee rows (direction 'fee'): the fees radar S-27.
  await txn(
    'p-nbe',
    'fee',
    500,
    today.plusDays(-6),
    merchant: 'ATM fee',
    feeType: 'atm',
  );
  await txn(
    'p-nbe',
    'fee',
    750,
    today.plusDays(-12),
    merchant: 'Transfer fee',
    feeType: 'transfer',
  );
  // Savings transfers for the money goal.
  for (final (i, off) in [(1, -95), (2, -65), (3, -35), (4, -4)]) {
    await txn(
      'p-nbe',
      'expense',
      200000,
      today.plusDays(off),
      category: _sys('savings'),
      merchant: 'Transfer to savings',
    );
    if (i == 4) break;
  }

  // Bills: one due in three days, one overdue by five, one later.
  for (final (rid, kind, name, minor, off) in [
    ('p-r-net', 'bill', 'WE Internet', 65000, 3),
    ('p-r-rent', 'bill', 'Apartment rent', 800000, -5),
    ('p-r-gym', 'subscription', 'Gym', 120000, 15),
  ]) {
    await db.customStatement(
      'INSERT INTO recurring_items (id, kind, status, name, amount_minor, '
      'currency, cadence, next_due_date, account_id, created_at) VALUES '
      "(?, ?, 'active', ?, ?, 'EGP', 'monthly', ?, 'p-nbe', ?)",
      [rid, kind, name, minor, _iso(today.plusDays(off)), created],
    );
  }

  final settings = await c.read(settingsRepositoryProvider.future);
  await settings.set(Settings.primaryCurrency, Currency.of('EGP'));
  _stage('raw seed done');
  return PlanSeedResult(
    transactions: n,
    goalIds: const {},
    streakRows: 0,
    recapPeriods: const [],
  );
}

/// The part that needs the running app's providers (goals repository, the
/// streak and recap jobs): called on the app's own container once it shows.
/// A bare container hung here on the emulator (T-433 run 47958810228).
Future<PlanSeedResult> seedPlanJobs(
  ProviderContainer c, {
  DateTime? now,
}) async {
  final n0 = now ?? DateTime.now();
  final today = CivilDate(n0.year, n0.month, n0.day);
  final db = await c.read(appDatabaseProvider.future);
  final txnCount =
      (await db
              .customSelect('SELECT count(*) AS n FROM transactions')
              .getSingle())
          .read<int>('n');
  final savIds = [
    for (final r
        in await db
            .customSelect(
              "SELECT id FROM transactions WHERE category_id = 'sys:savings' "
              'ORDER BY occurred_at',
            )
            .get())
      r.read<String>('id'),
  ];
  _stage('goals');
  // Goals through the app's repository.
  final repo = await c.read(goalsRepositoryProvider.future);
  final egp = Currency.of('EGP');
  final car = await repo.createMoneyGoal(
    name: 'New car',
    icon: 'car',
    target: Money(egp, 10000000),
    planned: Money(egp, 300000),
    targetDate: _iso(today.plusDays(400)),
  );
  for (final t in savIds.take(3)) {
    await repo.assignTransaction(car, t);
  }
  final gold = await repo.createGoldGoal(
    name: 'Wedding gold',
    icon: 'gold',
    karat: 21,
    targetMilligrams: 50000,
    plannedMilligrams: 2000,
  );
  await repo.addGoldManual(gold, 12500, date: today.plusDays(-40));
  final laptop = await repo.createMoneyGoal(
    name: 'Laptop',
    icon: 'laptop',
    target: Money(egp, 3000000),
    planned: Money(egp, 0),
  );
  await repo.addManual(laptop, Money(egp, 500000), date: today.plusDays(-120));
  await repo.archive(laptop);

  _stage('streak');
  // Streak and recaps through the real jobs.
  await c.read(streakRunProvider)().timeout(const Duration(seconds: 60));
  final streakRows =
      (await db
              .customSelect('SELECT count(*) AS n FROM streak_days')
              .getSingle())
          .read<int>('n');
  _stage('recap');
  final builder = await c.read(recapBuilderProvider.future);
  await builder.run().timeout(const Duration(seconds: 60));
  final periods = [
    for (final r
        in await db
            .customSelect(
              'SELECT period_start FROM recaps ORDER BY period_start DESC',
            )
            .get())
      r.read<String>('period_start'),
  ];
  return PlanSeedResult(
    transactions: txnCount,
    goalIds: {'car': car, 'gold': gold, 'laptop': laptop},
    streakRows: streakRows,
    recapPeriods: periods,
  );
}
