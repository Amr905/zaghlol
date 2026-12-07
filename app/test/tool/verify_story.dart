// Verify tour (PO "not implemented correctly" check): ONE realistic story on
// a REAL encrypted database, written through the app's real repositories,
// jobs and SMS ingestion. Synthetic data only: every merchant, amount and
// message below is invented (the SMS bodies follow the bundled synthetic NBE
// fixtures). Money is integer minor units.
//
// Today = Sun 6 Dec 2026 (fixed clock 10:00 UTC, Cairo +02:00), payday 25:
// the shown budget month is "December" = 25 Nov - 24 Dec 2026 (day 12 of 30).

import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol/core/catalog/catalog_providers.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/recap/data/recap_providers.dart';
import 'package:zaghlol/features/streak/data/streak_providers.dart';
import 'package:zaghlol/ingestion/bundled_registry.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../features/charts_plus/charts_plus_support.dart' show realOverrides;
import '../features/ingestion/support/ingest_harness.dart'
    show IngestWorld, sms;

/// Local noon (10:00 UTC) of a civil day.
int noon(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

/// One seeded transaction, kept so expected figures are computed from the
/// seed itself (never from the app).
final class SeedTxn {
  SeedTxn(
    this.id,
    this.account,
    this.direction,
    this.minor,
    this.currency,
    this.day, {
    this.category,
    this.merchant,
  });
  final String id;
  final String account;
  final String direction;
  final int minor;
  final String currency;
  final CivilDate day;
  final String? category;
  final String? merchant;
}

/// Ids of the system categories of the bundled catalog seed.
String sys(String code) => 'sys:$code';

final class Story {
  Story(this.world);
  final IngestWorld world;
  AppDatabase get db => world.db;
  final List<SeedTxn> txns = [];
  final Map<String, String> goalIds = {};
  String? recapPeriod;
  int streakRows = 0;
  final List<String> seedNotes = [];

  /// Counted expense rows (visible accounts) of [category] in [from..to].
  ({int count, int sum}) spend(
    String? category,
    CivilDate from,
    CivilDate to, {
    String currency = 'EGP',
    String? merchant,
  }) {
    var n = 0, s = 0;
    for (final t in txns) {
      if (t.account == 'hidden') continue;
      if (t.direction != 'expense') continue;
      if (t.currency != currency) continue;
      if (category != null && t.category != category) continue;
      if (merchant != null && t.merchant != merchant) continue;
      if (t.day < from || t.day > to) continue;
      n++;
      s += t.minor;
    }
    return (count: n, sum: s);
  }
}

final CivilDate storyToday = CivilDate(2026, 12, 6);
final CivilDate cycleStart = CivilDate(2026, 11, 25);
final CivilDate cycleEnd = CivilDate(2026, 12, 24);

Future<void> _account(
  AppDatabase db,
  String id,
  String kind,
  String label, {
  String? inst,
  String? last4,
  String currency = 'EGP',
  bool hidden = false,
  bool defaultCash = false,
}) => db.customStatement(
  'INSERT INTO accounts (id, institution_code, kind, label, last4, '
  'default_currency, is_hidden, is_default_cash, created_at, updated_at) '
  'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
  [
    id,
    inst,
    kind,
    label,
    last4,
    currency,
    hidden ? 1 : 0,
    defaultCash ? 1 : 0,
    noon(2026, 5, 20),
    noon(2026, 5, 20),
  ],
);

Future<void> _txn(Story s, SeedTxn t) async {
  s.txns.add(t);
  await s.db.customStatement(
    'INSERT INTO transactions (id, account_id, source, direction, '
    'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
    'merchant_raw, merchant_norm, category_id, is_internal, category_source, '
    'created_at, updated_at) '
    "VALUES (?, ?, 'manual', ?, ?, ?, ?, 120, ?, ?, ?, 0, ?, ?, ?)",
    [
      t.id,
      t.account,
      t.direction,
      t.minor,
      t.currency,
      noon(t.day.year, t.day.month, t.day.day),
      t.merchant,
      t.merchant?.toLowerCase(),
      t.category,
      t.category == null ? 'none' : 'user',
      noon(t.day.year, t.day.month, t.day.day),
      noon(t.day.year, t.day.month, t.day.day),
    ],
  );
}

/// Builds the whole story. Call inside `tester.runAsync`.
Future<Story> buildStory() async {
  final w = await IngestWorld.open(background: false);
  final s = Story(w);
  final db = w.db;
  final c = ProviderContainer(overrides: realOverrides(db));
  try {
    _log('1. The bundl');
    // 1. The bundled catalog (real system categories, ar + en names).
    await c.read(catalogSeedProvider.future);

    _log('2. Accounts.');
    // 2. Accounts.
    await _account(db, 'nbe', 'debit', 'NBE Visa', inst: 'nbe', last4: '4567');
    await _account(
      db,
      'cib',
      'credit',
      'CIB Platinum',
      inst: 'cib',
      last4: '8812',
    );
    await _account(db, 'cash', 'cash', 'Cash', defaultCash: true);
    await _account(
      db,
      'savacc',
      'account',
      'Savings account',
      inst: 'qnb',
      last4: '3301',
    );
    await _account(
      db,
      'usd',
      'account',
      'USD account',
      inst: 'hsbc',
      last4: '7710',
      currency: 'USD',
    );
    await _account(
      db,
      'hidden',
      'wallet',
      'Brother wallet',
      inst: 'vodafone_cash',
      last4: '9090',
      hidden: true,
    );
    await db.customStatement(
      'INSERT INTO account_balances (account_id, currency, balance_minor, '
      "as_of) VALUES ('nbe', 'EGP', 2450000, ?), ('savacc', 'EGP', 1200000, ?)",
      [noon(2026, 12, 6, 8), noon(2026, 12, 6, 8)],
    );

    _log('3. Budgets');
    // 3. Budgets (created 1 Jun, so the streak may count every day).
    Future<void> budget(
      String id,
      String? cat,
      int minor,
    ) => db.customStatement(
      'INSERT INTO budgets (id, category_id, currency, limit_minor, period, '
      "created_at) VALUES (?, ?, 'EGP', ?, 'cycle', ?)",
      [id, cat, minor, noon(2026, 6, 1)],
    );
    await budget('b-all', null, 2000000); // 20,000.00 a month
    await budget('b-din', sys('dining'), 300000); // 3,000.00
    await budget('b-gro', sys('groceries'), 500000); // 5,000.00
    await budget('b-tra', sys('transport'), 150000); // 1,500.00
    // Shopping, entertainment: no budget.

    _log('4. Six+');
    // 4. Six+ months of history, 1 Jun - 6 Dec 2026.
    var n = 0;
    String id() => 'x${(n++).toString().padLeft(4, '0')}';
    for (var d = CivilDate(2026, 6, 1); d <= storyToday; d = d.plusDays(1)) {
      final k = d.epochDay;
      if (d.day == 25) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'nbe',
            'income',
            3000000,
            'EGP',
            d,
            category: sys('income'),
            merchant: 'Salary ACME',
          ),
        );
      }
      if (k % 3 == 0) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'nbe',
            'expense',
            35000 + (k % 5) * 4000,
            'EGP',
            d,
            category: sys('groceries'),
            merchant: k % 2 == 0 ? 'Carrefour' : 'خير زمان',
          ),
        );
      }
      if (k % 4 == 0) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'cib',
            'expense',
            18000 + (k % 3) * 3000,
            'EGP',
            d,
            category: sys('dining'),
            merchant: 'Talabat',
          ),
        );
      }
      if (k % 7 == 0) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'cib',
            'expense',
            9500,
            'EGP',
            d,
            category: sys('dining'),
            merchant: 'كشري التحرير',
          ),
        );
      }
      if (k % 2 == 0) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'nbe',
            'expense',
            7500,
            'EGP',
            d,
            category: sys('transport'),
            merchant: 'Uber',
          ),
        );
      }
      if (k % 10 == 0) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'cib',
            'expense',
            90000,
            'EGP',
            d,
            category: sys('shopping'),
            merchant: 'Zara',
          ),
        );
      }
      if (d.day == 3) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'nbe',
            'expense',
            65000,
            'EGP',
            d,
            category: sys('bills'),
            merchant: 'WE Internet',
          ),
        );
      }
      if (d.day == 12) {
        await _txn(
          s,
          SeedTxn(
            id(),
            'nbe',
            'expense',
            48000,
            'EGP',
            d,
            category: sys('bills'),
            merchant: 'كهرباء القاهرة',
          ),
        );
      }
    }
    // A few USD rows (never summed with EGP).
    for (final (day, minor, m) in [
      (CivilDate(2026, 11, 28), 1299, 'Spotify'),
      (CivilDate(2026, 12, 2), 4500, 'Amazon US'),
      (CivilDate(2026, 10, 20), 2000, 'Spotify'),
    ]) {
      await _txn(
        s,
        SeedTxn(
          id(),
          'usd',
          'expense',
          minor,
          'USD',
          day,
          category: day.month == 12 ? sys('shopping') : sys('subscriptions'),
          merchant: m,
        ),
      );
    }
    // A hidden ("not mine") account with spend this month.
    await _txn(
      s,
      SeedTxn(
        'hid1',
        'hidden',
        'expense',
        150000,
        'EGP',
        CivilDate(2026, 12, 1),
        category: sys('dining'),
        merchant: 'Talabat',
      ),
    );
    // A cash-covered payment (after the ATM withdrawal below).
    await _txn(
      s,
      SeedTxn(
        'cash1',
        'cash',
        'expense',
        30000,
        'EGP',
        CivilDate(2026, 12, 3),
        category: sys('groceries'),
        merchant: 'فكهاني الحي',
      ),
    );
    // Savings transfers (put towards the car goal below).
    for (final (i, day) in [
      (1, CivilDate(2026, 9, 26)),
      (2, CivilDate(2026, 10, 26)),
      (3, CivilDate(2026, 11, 26)),
    ]) {
      await _txn(
        s,
        SeedTxn(
          'sav$i',
          'nbe',
          'expense',
          200000,
          'EGP',
          day,
          category: sys('savings'),
          merchant: 'Transfer to savings',
        ),
      );
    }

    _log('5. Bank SMS');
    // One more Savings transfer, not yet in any goal (S-12 "put towards").
    await _txn(
      s,
      SeedTxn(
        'sav4',
        'nbe',
        'expense',
        100000,
        'EGP',
        CivilDate(2026, 12, 5),
        category: sys('savings'),
        merchant: 'Transfer to savings',
      ),
    );

    // 5. Bank SMS through the real ingestion (synthetic NBE bodies).
    final registry = await preloadBundledRegistry();
    Future<void> ingest(String id, String body, int rx) async {
      w.clockMs = rx + 500;
      await w.useCase(registry: registry)([
        sms(id, body, source: 'NBE', rx: rx),
      ]);
    }

    const atm =
        'NBE: ATM withdrawal EGP 2005.00 incl. fee EGP 5.00 with card **4567. '
        'Avl Bal EGP 24500.00';
    const fee =
        'NBE: Transfer fee EGP 7.50 charged to card **4567. '
        'Avl Bal EGP 26505.00';
    const buy =
        'البنك الأهلي المصري: تم خصم 340.00 جم ببطاقة فيزا **4567 لدى AMAZON EG. '
        'الرصيد المتاح 26512.50 جم';
    await ingest('sms-fee', fee, noon(2026, 11, 29, 7));
    await ingest('sms-buy', buy, noon(2026, 11, 30, 9));
    await ingest('sms-atm', atm, noon(2026, 12, 2, 8));
    // The same ATM message again (a duplicate delivery).
    await ingest('sms-atm-dup', atm, noon(2026, 12, 2, 8) + 60000);
    final ingested = await db
        .customSelect(
          'SELECT t.id, t.direction, t.amount_minor, t.category_id, '
          't.merchant_raw, t.account_id, t.occurred_at FROM transactions t '
          "WHERE t.source <> 'manual' ORDER BY t.occurred_at",
        )
        .get();
    for (final r in ingested) {
      final d = r.data;
      s.seedNotes.add(
        'ingested: dir=${d['direction']} amt=${d['amount_minor']} '
        'cat=${d['category_id']} merchant=${d['merchant_raw']} '
        'acc=${d['account_id']}',
      );
      final at = d['occurred_at']! as int;
      s.txns.add(
        SeedTxn(
          d['id']! as String,
          d['account_id']! as String,
          d['direction']! as String,
          d['amount_minor']! as int,
          'EGP',
          CivilDate.fromLocalMs(at, 120),
          category: d['category_id'] as String?,
          merchant: d['merchant_raw'] as String?,
        ),
      );
    }
    final notes = await db.customSelect('SELECT * FROM fee_notes').get();
    for (final r in notes) {
      s.seedNotes.add('fee_note: ${r.data}');
    }

    _log('6. Recurring');
    // 6. Recurring: one due in 3 days, one overdue, one later.
    for (final (rid, kind, name, minor, due) in [
      ('r-net', 'bill', 'WE Internet', 65000, '2026-12-09'),
      ('r-rent', 'bill', 'إيجار الشقة', 800000, '2026-12-01'),
      ('r-gym', 'subscription', 'Gold\'s Gym', 120000, '2026-12-20'),
    ]) {
      await db.customStatement(
        'INSERT INTO recurring_items (id, kind, status, name, amount_minor, '
        "currency, cadence, next_due_date, account_id, created_at) VALUES "
        "(?, ?, 'active', ?, ?, 'EGP', 'monthly', ?, 'nbe', ?)",
        [rid, kind, name, minor, due, noon(2026, 6, 1)],
      );
    }

    _log('7. Settings');
    // 7. Settings: primary EGP, show streak on Home.
    final settings = await c.read(settingsRepositoryProvider.future);
    await settings.set(Settings.primaryCurrency, Currency.of('EGP'));

    _log('8. Streak');
    // 8. Streak (the real close job) and the recap (the real builder).
    // The app keeps these alive under its widgets; a bare container must
    // listen, or a stream-backed setting never completes.
    c.listen(primaryCurrencyProvider, (_, _) {});
    c.listen(streakShowProvider, (_, _) {});
    c.listen(streakCloseJobProvider, (_, _) {});
    c.listen(recapBuilderProvider, (_, _) {});
    c.listen(goalsRepositoryProvider, (_, _) {});
    await c.read(streakRunProvider)().timeout(const Duration(seconds: 30));
    s.streakRows =
        (await db
                .customSelect('SELECT count(*) AS n FROM streak_days')
                .getSingle())
            .read<int>('n');
    _log('recap');
    final recap = await (await c.read(recapBuilderProvider.future))
        .run()
        .timeout(const Duration(seconds: 30));
    s.seedNotes.add('recap built: ${recap.built}');
    final rp = await db.customSelect('SELECT period_start FROM recaps').get();
    s.recapPeriod = rp.isEmpty ? null : rp.first.read<String>('period_start');
    return s;
  } finally {
    c.dispose();
  }
}

/// Phase 2: the three goals (after the "goal question" shot of Home).
Future<void> addGoals(Story s) async {
  final c = ProviderContainer(overrides: realOverrides(s.db));
  c.listen(primaryCurrencyProvider, (_, _) {});
  c.listen(streakCloseJobProvider, (_, _) {});
  c.listen(goalsRepositoryProvider, (_, _) {});
  try {
    final repo = await c.read(goalsRepositoryProvider.future);
    final egp = Currency.of('EGP');
    final car = await repo.createMoneyGoal(
      name: 'عربية جديدة',
      icon: 'car',
      target: Money(egp, 10000000),
      planned: Money(egp, 300000),
      targetDate: '2027-12-31',
    );
    for (final t in ['sav1', 'sav2', 'sav3']) {
      await repo.assignTransaction(car, t);
    }
    final gold = await repo.createGoldGoal(
      name: 'دهب الشبكة',
      icon: 'gold',
      karat: 21,
      targetMilligrams: 50000,
      plannedMilligrams: 2000,
    );
    await repo.addGoldManual(gold, 12500, date: CivilDate(2026, 10, 1));
    final laptop = await repo.createMoneyGoal(
      name: 'Laptop',
      icon: 'laptop',
      target: Money(egp, 3000000),
      planned: Money(egp, 0),
    );
    await repo.addManual(
      laptop,
      Money(egp, 500000),
      date: CivilDate(2026, 8, 1),
    );
    await repo.archive(laptop);
    s.goalIds.addAll({'car': car, 'gold': gold, 'laptop': laptop});
    // The goal changes what the streak's limit is from today on: re-run.
    await c.read(streakRunProvider)();
  } finally {
    c.dispose();
  }
}

Future<List<Map<String, Object?>>> q(
  AppDatabase db,
  String sql, [
  List<Object> args = const [],
]) async => [
  for (final r
      in await db
          .customSelect(sql, variables: [for (final a in args) _v(a)])
          .get())
    r.data,
];

Variable<Object> _v(Object a) =>
    a is int ? Variable.withInt(a) : Variable.withString(a as String);

void _log(String s) {
  // ignore: avoid_print
  print('STORY ${DateTime.now().toIso8601String()} $s');
}
