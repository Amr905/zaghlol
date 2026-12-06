// T-421 (charts-plus tech spec 7): the three CHARTS-PLUS budgets on 10,000
// transactions over two years (about 14 a day), 3 accounts, 2 currencies,
// 60 merchants, 12 categories, on an encrypted database in drift's
// background isolate (the app's executor). Tagged `benchmark`: excluded from
// the normal run. Each case runs cold (a fresh container, so a fresh memo)
// 7 times after a warm-up; the gate is the 6th fastest (about p85). Synthetic
// data; the output carries numbers only.
//
//  compare average, categories / merchants / cards ... < 150 ms each
//  compare, every basis of Categories ................ < 300 ms
//  category page, cold memo, all sections ............ < 300 ms
//  category page first frame (widget pump) ........... < 1 s
//  Ask: paceDrivers / topSpendDay (5 years) / monthEnd < 100 ms each
//  EXPLAIN QUERY PLAN of the EXECUTED statements (FU-541)
@Tags(['benchmark'])
library;

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor, Value, Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/app_database_opener.dart'
    show defaultDbExecutor;
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart'
    show askEngineProvider, askForecastEnabledProvider;
import 'package:zaghlol/features/ask/domain/chart_ask_chips.dart';
import 'package:zaghlol/features/insights/application/chart_compare_providers.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/chart_period_selection.dart';
import 'package:zaghlol/features/insights/presentation/category_page/category_page_screen.dart';
import 'package:zaghlol/features/insights/presentation/v2/category_page_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/db_open_harness.dart';
import '../../core/db/financial_fixtures.dart' show account;
import '../../support/fake_secret_store.dart';
import 'charts_plus_support.dart';

/// Records every SELECT while [on].
final class _Log extends QueryInterceptor {
  bool on = false;
  final List<({String sql, List<Object?> args})> seen = [];

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor parent,
    String statement,
    List<Object?> args,
  ) {
    if (on) seen.add((sql: statement, args: List.of(args)));
    return parent.runSelect(statement, args);
  }
}

/// 10k rows, 2 years, as the T-105 benchmark builds them, plus budgets.
Future<void> seed10k(AppDatabase db) async {
  for (final (id, kind) in [
    ('acc1', 'debit'),
    ('acc2', 'credit'),
    ('acc3', 'wallet'),
  ]) {
    await db
        .into(db.accounts)
        .insert(account(id, kind: kind, last4: '${1000 + id.hashCode % 8000}'));
  }
  const buckets = ['needs', 'wants', 'obligations', 'savings', 'giving'];
  for (var i = 0; i < 12; i++) {
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: 'cat$i',
            nameAr: 'c$i',
            nameEn: 'c$i',
            icon: 'x',
            color: '#000000',
            bucket: buckets[i % buckets.length],
            sort: i,
            isCustom: const Value(1),
          ),
        );
  }
  final start = DateTime.utc(2025, 1, 1).millisecondsSinceEpoch;
  var seed = 12345;
  int next(int n) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed % n;
  }

  await db.transaction(() async {
    for (var chunk = 0; chunk < 10; chunk++) {
      await db.batch((b) {
        for (var i = chunk * 1000; i < (chunk + 1) * 1000; i++) {
          final dir = i % 10 == 0 ? 'income' : 'expense';
          final cur = i % 7 == 0 ? 'USD' : 'EGP';
          b.customStatement(
            'INSERT INTO transactions (id, account_id, source, direction, '
            'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
            'merchant_raw, merchant_norm, category_id, is_internal, '
            'category_source, created_at, updated_at) '
            "VALUES (?, ?, 'sms', ?, ?, ?, ?, 120, ?, ?, ?, ?, 'none', 0, 0)",
            [
              't$i',
              'acc${1 + next(3)}',
              dir,
              1000 + next(500000),
              cur,
              start + next(730) * 86400000 + next(86400000),
              'Shop ${next(60)}',
              'shop ${next(60)}',
              'cat${next(12)}',
              i % 25 == 0 ? 1 : 0,
            ],
          );
        }
      });
    }
    await db.customStatement(
      'INSERT INTO offset_links (id, kind, expense_txn_id, source_txn_id, '
      'amount_minor, created_at) '
      "SELECT 'l' || e.id, 'refund', e.id, s.id, 100, 0 "
      'FROM transactions e JOIN transactions s ON s.currency = e.currency '
      "AND s.direction = 'income' AND s.amount_minor >= 100 "
      "WHERE e.direction = 'expense' AND e.amount_minor >= 100 "
      'GROUP BY e.id LIMIT 500',
    );
  });
  await db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: 'b0',
          currency: 'EGP',
          limitMinor: 50000000,
          period: 'cycle',
          createdAt: 0,
        ),
      );
}

/// Reads an auto-dispose provider's future with a listener, so it is not
/// disposed while the read is in flight (the screens listen the same way).
Future<Object?> hold(
  ProviderContainer c,
  ProviderListenable<Object?> p,
  ProviderListenable<Future<Object?>> f,
) {
  c.listen(p, (_, _) {});
  return c.read(f);
}

/// The 6th fastest of 7 cold runs after one warm-up.
Future<int> gate(Future<void> Function() run) async {
  await run();
  final times = <int>[];
  for (var i = 0; i < 7; i++) {
    final sw = Stopwatch()..start();
    await run();
    times.add(sw.elapsedMilliseconds);
  }
  times.sort();
  return times[5];
}

void main() {
  late DbWorld world;
  late AppDatabase db;
  final log = _Log();

  setUpAll(() async {
    await initDateFormatting();
    world = await DbWorld.create(FakeSecretStore(), tag: 't421');
    db = openedDb(
      await world.open(
        executor: (f, k, g) => defaultDbExecutor(f, k, g).interceptWith(log),
      ),
    );
    await seed10k(db);
  });
  tearDownAll(() async {
    await db.close();
    await world.dispose();
  });

  /// A cold app container (fresh chart repository, so a fresh memo).
  ProviderContainer cold() {
    final c = ProviderContainer(
      overrides: [
        ...realOverrides(db),
        askForecastEnabledProvider.overrideWithValue(true),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> compare(ChartId chart, CompareBasis basis) async {
    final c = cold();
    final d = await hold(
      c,
      chartCompareProvider((chart, 'EGP', basis)),
      chartCompareProvider((chart, 'EGP', basis)).future,
    );
    expect(d, isNotNull);
    c.dispose();
  }

  group('compare (D-110)', () {
    for (final chart in const [
      ChartId.categoryDonut,
      ChartId.topMerchants,
      ChartId.cardsSplit,
    ]) {
      test('compare average, ${chart.name} < 150 ms', () async {
        final ms = await gate(() => compare(chart, CompareBasis.average));
        // ignore: avoid_print
        print('BENCH compare average ${chart.name}: p85 $ms ms');
        expect(ms, lessThan(150));
      });
    }

    test('compare, every basis of Categories < 300 ms', () async {
      final ms = await gate(() async {
        for (final b in CompareBasis.values) {
          await compare(ChartId.categoryDonut, b);
        }
      });
      // ignore: avoid_print
      print('BENCH compare previous+average+lastYear categories: p85 $ms ms');
      expect(ms, lessThan(300));
    });
  });

  group('category page (D-111)', () {
    const key = CategoryPageKey('EGP', 'cat3', ChartPeriodSelection.thisCycle);

    test('category page, cold memo, all sections < 300 ms', () async {
      final ms = await gate(() async {
        final c = cold();
        await Future.wait<Object?>([
          hold(
            c,
            categoryPageFiguresProvider(key),
            categoryPageFiguresProvider(key).future,
          ),
          hold(
            c,
            categoryPageCountProvider(key),
            categoryPageCountProvider(key).future,
          ),
          hold(
            c,
            categoryPagePeriodsProvider(key),
            categoryPagePeriodsProvider(key).future,
          ),
          hold(
            c,
            categoryPagePlacesProvider(key),
            categoryPagePlacesProvider(key).future,
          ),
          hold(
            c,
            categoryPageTipProvider(key),
            categoryPageTipProvider(key).future,
          ),
          hold(
            c,
            categoryPagePreviousProvider(key),
            categoryPagePreviousProvider(key).future,
          ),
        ]);
        c.dispose();
      });
      // ignore: avoid_print
      print('BENCH category page sections: p85 $ms ms');
      expect(ms, lessThan(300));
    });
  });

  group('Ask intents (D-112)', () {
    final resolved = ChartPeriodSelection.thisCycle.resolveAll(
      today,
      PaydaySchedule.single(25),
    );
    final fiveYears = ChartPeriodSelection.custom(
      CivilDate(2022, 1, 1),
      today,
    ).resolveAll(today, PaydaySchedule.single(25));

    Future<void> ask(ChartAskChip chip, ResolvedChartPeriod r) async {
      final c = cold();
      final engine = await c.read(askEngineProvider.future);
      final sw = Stopwatch()..start();
      final a = await engine.askResolved(bindChartAskChip(chip, r, 'EGP'));
      _lastMs = sw.elapsedMilliseconds;
      expect(a.runtimeType.toString(), isNot(contains('Unavailable')));
      // The engine reads the primary currency without waiting; let that
      // finish before the container goes (it is not part of the timing).
      await Future<void>.delayed(const Duration(milliseconds: 40));
      c.dispose();
    }

    for (final (name, chip, r) in [
      ('paceDrivers', ChartAskChip.paceDrivers, resolved),
      ('topSpendDay, 5-year custom range', ChartAskChip.topSpendDay, fiveYears),
      ('monthEndLeft', ChartAskChip.monthEndLeft, resolved),
    ]) {
      test('$name < 100 ms', () async {
        await ask(chip, r); // warm-up
        final times = <int>[];
        for (var i = 0; i < 7; i++) {
          await ask(chip, r);
          times.add(_lastMs);
        }
        times.sort();
        // ignore: avoid_print
        print('BENCH ask $name: p85 ${times[5]} ms');
        expect(times[5], lessThan(100));
      });
    }
  });

  // FU-541: the plan of the statements the repository EXECUTES (captured
  // from the executor), not SQL rebuilt here. Tech spec 7: every new query
  // reads `transactions` through ix_txn_currency_time or ix_txn_category_time
  // and never scans the table.
  test('EXPLAIN QUERY PLAN of the executed statements: no SCAN of '
      'transactions', () async {
    log.seen.clear();
    log.on = true;
    final c = cold();
    for (final chart in const [
      ChartId.categoryDonut,
      ChartId.topMerchants,
      ChartId.cardsSplit,
    ]) {
      for (final b in CompareBasis.values) {
        await hold(
          c,
          chartCompareProvider((chart, 'EGP', b)),
          chartCompareProvider((chart, 'EGP', b)).future,
        );
      }
    }
    for (final id in const ['cat3', 'cat7']) {
      final key = CategoryPageKey('EGP', id, ChartPeriodSelection.thisCycle);
      await hold(
        c,
        categoryPageFiguresProvider(key),
        categoryPageFiguresProvider(key).future,
      );
      await hold(
        c,
        categoryPageCountProvider(key),
        categoryPageCountProvider(key).future,
      );
      await hold(
        c,
        categoryPagePeriodsProvider(key),
        categoryPagePeriodsProvider(key).future,
      );
      await hold(
        c,
        categoryPagePlacesProvider(key),
        categoryPagePlacesProvider(key).future,
      );
      await hold(
        c,
        categoryPageTipProvider(key),
        categoryPageTipProvider(key).future,
      );
    }
    final engine = await c.read(askEngineProvider.future);
    final resolved = ChartPeriodSelection.thisCycle.resolveAll(
      today,
      PaydaySchedule.single(25),
    );
    for (final chip in const [
      ChartAskChip.paceDrivers,
      ChartAskChip.topSpendDay,
      ChartAskChip.monthEndLeft,
    ]) {
      await engine.askResolved(bindChartAskChip(chip, resolved, 'EGP'));
    }
    log.on = false;
    final executed = [
      for (final s in log.seen)
        if (s.sql.contains('transactions')) s,
    ];
    expect(executed.length, greaterThan(20));

    Variable<Object> v(Object? o) => switch (o) {
      int() => Variable.withInt(o) as Variable<Object>,
      String() => Variable.withString(o) as Variable<Object>,
      double() => Variable.withReal(o) as Variable<Object>,
      null => const Variable<Object>(null),
      _ => throw StateError('argument type ${o.runtimeType}'),
    };

    // Per distinct statement: how it reads `transactions`. A SEARCH through
    // ix_txn_currency_time / ix_txn_category_time is the rule. A plain SCAN
    // (no index) never is. The cash-cover CTE (`cash_ev`, in every chart
    // statement since T-114) and the cash-pool probe walk an index over the
    // whole cash ledger by design: they are listed, not failed.
    final tableScans = <String>[];
    final withoutSearch = <String>[];
    var searched = 0;
    var cashIndexScans = 0;
    final distinct = <String>{};
    for (final s in executed) {
      if (!distinct.add(s.sql)) continue; // one plan per distinct statement
      final rows = await db
          .customSelect(
            'EXPLAIN QUERY PLAN ${s.sql}',
            variables: [for (final a in s.args) v(a)],
          )
          .get();
      final plan = [for (final r in rows) r.read<String>('detail')];
      final onTxn = plan.where(
        (d) => RegExp(r'^(SCAN|SEARCH) (t|transactions)( |$)').hasMatch(d),
      );
      final bare = onTxn.where(
        (d) => d.startsWith('SCAN') && !d.contains('INDEX'),
      );
      if (bare.isNotEmpty) tableScans.add('${bare.first} <- ${_head(s.sql)}');
      final search = onTxn.any(
        (d) =>
            d.startsWith('SEARCH') &&
            (d.contains('ix_txn_currency_time') ||
                d.contains('ix_txn_category_time')),
      );
      if (search) {
        searched++;
      } else {
        withoutSearch.add(s.sql);
      }
      cashIndexScans += onTxn
          .where((d) => d.startsWith('SCAN') && d.contains('INDEX'))
          .length;
    }
    // ignore: avoid_print
    print(
      'PLAN statements executed ${executed.length}, distinct ${distinct.length}: '
      'SEARCH via a time index $searched, other ${withoutSearch.length}, '
      'plain table scans ${tableScans.length}, index scans (cash ledger) '
      '$cashIndexScans',
    );
    expect(tableScans, isEmpty, reason: tableScans.join('\n'));
    // Every period-bounded statement searches a time index. The ones that do
    // not are the cash ledger (CTE and probe), the refund links and the goal
    // entries: none of them is bounded by a period.
    final other = RegExp(
      r"cash_ev|l\.expense_txn_id|e\.goal_id|a\.kind = 'cash'",
    );
    expect(
      [
        for (final q in withoutSearch)
          if (!other.hasMatch(q)) _head(q),
      ],
      isEmpty,
      reason: 'a statement reads transactions without a time index',
    );
    expect(searched, greaterThanOrEqualTo(10));
  });

  testWidgets('category page first frame < 1 s at 10k rows', (t) async {
    // A foreground database (a widget test's fake clock cannot run the
    // isolate), the same 10k rows.
    final w = await t.runAsync(
      () => DbWorld.create(FakeSecretStore(), tag: 't421w'),
    );
    final wdb = (await t.runAsync(
      () async => openedDb(await w!.open(executor: foregroundExecutor)),
    ))!;
    await t.runAsync(() => seed10k(wdb));
    await t.binding.setSurfaceSize(const Size(390, 2400));
    Widget page() => realHarness(
      const CategoryPageScreen(
        pageKey: CategoryPageKey('EGP', 'cat3', ChartPeriodSelection.thisCycle),
      ),
      db: wdb,
    );
    // A first pump warms the harness itself (theme, localisations); the
    // page is then pumped from nothing, as when a route is pushed.
    await t.pumpWidget(page());
    await t.pump();
    final times = <int>[];
    for (var i = 0; i < 5; i++) {
      await t.pumpWidget(const SizedBox());
      final sw = Stopwatch()..start();
      await t.pumpWidget(page());
      await t.pump();
      times.add(sw.elapsedMilliseconds);
    }
    times.sort();
    final first = times[2];
    // The frame is there: the back button and the layout (the title waits
    // for the category rows, which the Charts screen has already loaded when
    // the page is opened from it).
    expect(find.byKey(const Key('cat-page-back')), findsOneWidget);
    // ignore: avoid_print
    print(
      'BENCH category page first frame: median $first ms, max ${times.last} ms',
    );
    expect(first, lessThan(1000));
    await settleDb(t, rounds: 20);
    expect(find.byKey(const Key('cat-page-title')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() async {
      await wdb.close();
      await w!.dispose();
    });
    await t.binding.setSurfaceSize(null);
  });
}

int _lastMs = 0;

String _head(String sql) {
  final s = sql.replaceAll(RegExp(r'\s+'), ' ');
  return s.length > 140 ? '${s.substring(0, 140)}...' : s;
}
