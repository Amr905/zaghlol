// T-401: PLAN-AHEAD performance budgets (docs/03-technical/performance-
// budgets.md). Tagged `benchmark`: excluded from normal runs, run serially in
// app-ci's `perf` job. Each gate is the 6th fastest of 7 runs after a warm-up
// (ignores one stray GC pause, not a slow path). Budgets are a deliberate
// multiple of the host numbers printed below. Synthetic data only; the output
// carries numbers only.
//
//   Home first frame (strip + streak card + recap banner)   widget pump
//   Forecast build, 35 days                                  domain + S-26
//   Recap build, a full month                                real db
//   Goals list, 50 goals                                     list + set-aside
@Tags(['benchmark'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart'
    show ForecastReady;
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/goals/presentation/goals_screen.dart';
import 'package:zaghlol/features/home/application/home_plan_providers.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/data/recap_builder.dart';
import 'package:zaghlol/features/recap/presentation/recap_home_banner.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../core/db/financial_fixtures.dart';
import '../../support/golden_matrix.dart';
import '../../support/hide_amounts_support.dart';
import '../budget/presentation/budget_test_support.dart' as budget_t;
import '../forecast/presentation/forecast_test_support.dart' as fc;
import '../goals/presentation/goals_ui_support.dart' as g;
import '../home/presentation/home_harness.dart' as hh;
import '../recap/presentation/recap_harness.dart' as rh;

import 'package:zaghlol/features/goals/presentation/goals_ui_providers.dart'
    show archivedGoalsProvider, goalsOverviewProvider;

const int _homeFrameBudgetMs = 1500;
const int _forecastBuildBudgetMs = 50;
const int _forecastScreenBudgetMs = 1000;
const int _recapBuildBudgetMs = 1000;
const int _goalsSetAsideBudgetMs = 200;
const int _goalsListBudgetMs = 1500;

int _at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

/// 6th fastest of 7 measured runs after one warm-up.
Future<int> _gate(String name, Future<int> Function() once) async {
  await once();
  final times = [for (var i = 0; i < 7; i++) await once()]..sort();
  // ignore: avoid_print
  print('$name ms: $times');
  return times[5];
}

class _Today extends TodayNotifier {
  @override
  CivilDate build() => CivilDate(2026, 12, 2);
}

void main() {
  setUpAll(initDateFormatting);

  testWidgets('Home first frame with strip, streak card and banner', (
    tester,
  ) async {
    final period = RecapPeriod('2026-11-01', [
      rh.entryOf(rh.goodFigures(rh.egp)),
    ]);
    Future<int> once() async {
      final sw = Stopwatch()..start();
      await hh.pumpHome(
        tester,
        locale: const Locale('ar', 'EG'),
        platform: TargetPlatform.android,
        value: hh.model(review: 1),
        hideAmounts: HideAmountsHarness(),
        extraOverrides: [
          todayProvider.overrideWith(_Today.new),
          homeNextDueProvider.overrideWith(
            (ref) async => UpcomingDue(
              itemId: 'i',
              name: 'Synthetic bill',
              kind: 'bill',
              date: CivilDate(2026, 12, 4),
              amount: hh.egpM(450),
            ),
          ),
          homeStreakProvider.overrideWith(
            (ref) async => HomeStreak(
              run: 6,
              best: 9,
              dots: const [
                StreakDot.kept,
                StreakDot.kept,
                StreakDot.kept,
                StreakDot.today,
                StreakDot.future,
                StreakDot.future,
                StreakDot.future,
              ],
              weekStart: CivilDate(2026, 11, 28),
            ),
          ),
          homeAfterGoalsProvider.overrideWith((ref) async => true),
          recapPeriodsProvider.overrideWith((ref) async => [period]),
        ],
      );
      sw.stop();
      expect(find.byKey(const ValueKey('home-next-due')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-streak')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-recap-banner')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      return sw.elapsedMilliseconds;
    }

    expect(await _gate('home first frame', once), lessThan(_homeFrameBudgetMs));
  });

  test('forecast build, 35 days with 120 dues, < 50 ms', () async {
    final egp = Currency.of('EGP');
    Money m(int major) => Money(egp, major * 100);
    final today = CivilDate(2026, 11, 17);
    Future<int> once() async {
      final sw = Stopwatch()..start();
      final result = buildForecast(
        start: m(20000),
        today: today,
        lastDay: today.plusDays(34),
        dues: [
          for (var i = 0; i < 120; i++)
            ForecastItem(
              id: 'due:$i',
              date: today.plusDays(i % 35),
              amount: m(100 + i),
              label: 'Bill $i',
              estimated: i.isEven,
            ),
        ],
        incomes: [
          ForecastItem(
            id: 'inc',
            date: today.plusDays(10),
            amount: m(9000),
            label: 'Pay',
          ),
        ],
        setAside: m(1500),
        everydayPerDay: m(150),
        warnBelow: m(1000),
      );
      sw.stop();
      expect(result.days, hasLength(35));
      return sw.elapsedMilliseconds;
    }

    expect(
      await _gate('forecast build', once),
      lessThan(_forecastBuildBudgetMs),
    );
  });

  testWidgets('forecast screen, 35 days, first frame', (tester) async {
    final view = fc.sampleView();
    Future<int> once() async {
      await tester.binding.setSurfaceSize(const Size(390, 1500));
      final sw = Stopwatch()..start();
      await tester.pumpWidget(
        budget_t.harness(
          const ForecastScreen(),
          locale: const Locale('ar', 'EG'),
          overrides: fc.forecastOverrides(ForecastReady(view)),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      sw.stop();
      expect(find.byType(ForecastScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      return sw.elapsedMilliseconds;
    }

    expect(
      await _gate('forecast screen', once),
      lessThan(_forecastScreenBudgetMs),
    );
    await tester.binding.setSurfaceSize(null);
  });

  test('recap build, a full month of 3,000 rows, < 1 s', () async {
    final edb = await EncryptedDb.open();
    addTearDown(edb.close);
    final db = edb.db;
    await db.into(db.accounts).insert(account('acc1'));
    var seed = 4242;
    int next(int n) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed % n;
    }

    await db.transaction(() async {
      await db.batch((b) {
        for (var i = 0; i < 3000; i++) {
          b.customStatement(
            'INSERT INTO transactions (id, account_id, source, direction, '
            'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
            'is_internal, merchant_norm, category_source, created_at, '
            "updated_at) VALUES (?, 'acc1', 'sms', ?, ?, 'EGP', ?, 120, 0, "
            "?, 'none', 0, 0)",
            [
              't$i',
              i % 20 == 0 ? 'income' : 'expense',
              1000 + next(200000),
              _at(2026, 11, 1 + next(30), next(24)),
              'merchant ${next(60)}',
            ],
          );
        }
      });
    });
    final built = _at(2026, 12, 1);
    final settings = SettingsRepository(SettingsDao(db), nowMs: () => built);
    final goalEntries = {Currency.of('EGP'): Money(Currency.of('EGP'), 150000)};

    Future<int> once() async {
      // A fresh "built through" mark so every run builds the recap.
      await db.customStatement("DELETE FROM recaps");
      await db.customStatement("DELETE FROM settings WHERE key LIKE 'recap.%'");
      final builder = RecapBuilder(
        db: db,
        cycles: CycleRepository(
          db,
          nowUtcMs: () => built,
          zone: const FixedLocalZone(120),
        ),
        settings: settings,
        schedule: () async => PaydaySchedule.single(1),
        goalEntries: (_) async => goalEntries,
        nowMs: () => built,
        zone: const FixedLocalZone(120),
        enabled: true,
      );
      final sw = Stopwatch()..start();
      final r = await builder.run();
      sw.stop();
      expect(r.built, isNotEmpty);
      return sw.elapsedMilliseconds;
    }

    expect(await _gate('recap build', once), lessThan(_recapBuildBudgetMs));
  }, timeout: const Timeout(Duration(minutes: 5)));

  group('goals, 50 goals', () {
    testWidgets('list first frame', (tester) async {
      final goals = [
        for (var i = 0; i < 50; i++)
          g.view(
            g.row(
              'g$i',
              'Goal $i',
              target: 1000000 + i * 1000,
              date: '2027-06-25',
              planned: 50000,
            ),
            [g.deposit(10000 + i * 100)],
          ),
      ];
      Future<int> once() async {
        final sw = Stopwatch()..start();
        await g.pumpGoals(
          tester,
          const GoalsScreen(),
          locale: const Locale('ar', 'EG'),
          overrides: [
            goalsOverviewProvider.overrideWith((ref) async => goals),
            archivedGoalsProvider.overrideWith((ref) async => const []),
          ],
          size: const Size(390, 900),
        );
        sw.stop();
        expect(find.byType(GoalsScreen), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        return sw.elapsedMilliseconds;
      }

      expect(await _gate('goals list', once), lessThan(_goalsListBudgetMs));
    });

    test('set-aside for 50 goals with entries, real db', () async {
      final edb = await EncryptedDb.open();
      addTearDown(edb.close);
      final db = edb.db;
      var seq = 0;
      final now = DateTime.utc(2026, 11, 10, 10);
      final repo = GoalsRepository(
        db,
        nowMs: () => now.millisecondsSinceEpoch,
        newId: () => 'g${seq++}',
        offsetMinAt: (_) => 120,
      );
      final egp = Currency.of('EGP');
      for (var i = 0; i < 50; i++) {
        final id = await repo.createMoneyGoal(
          name: 'Goal $i',
          icon: 'trip',
          target: Money(egp, 500000),
          planned: Money(egp, 20000),
        );
        await repo.addManual(id, Money(egp, 5000));
      }
      final cycle = PaydaySchedule.single(1).cycleOn(CivilDate(2026, 11, 10));
      Future<int> once() async {
        final sw = Stopwatch()..start();
        final aside = await repo.setAsideByCurrency(cycle);
        sw.stop();
        expect(aside[egp]!.minor, 50 * 15000);
        return sw.elapsedMilliseconds;
      }

      expect(
        await _gate('goals set-aside', once),
        lessThan(_goalsSetAsideBudgetMs),
      );
    }, timeout: const Timeout(Duration(minutes: 5)));
  });
}
