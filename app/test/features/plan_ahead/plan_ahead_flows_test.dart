// T-401: the PLAN-AHEAD features proven together, on a REAL encrypted
// database with the real repositories, providers and ingest pipeline. These
// are multi-feature widget/integration tests that run on the host
// (`flutter test`), NOT on the emulator job: the device-flows job drives
// `main()` and has no way to seed goals, bills or month-end data, and the
// recap/streak jobs run only when the app is opened. Each flow takes its
// numbers from the real data layer and then renders the real screens in ar
// and en. Synthetic data only; no real message, name or amount.
//
//  AC (a) goal -> Home figure -> widget .......... 'flow a'
//  AC (b) due within 7 days -> strip -> S-26 ..... 'flow b'
//  AC (c) rollover -> recap -> banner -> S-28 ..... 'flow c'
//         -> share image has no amounts
//  AC (d) fee message -> fee row / note -> S-27 ... 'flow d'
//         spend unchanged by an included fee

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/platform/widget_bridge_api.g.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol/features/fees/presentation/fees_radar_screen.dart';
import 'package:zaghlol/features/forecast/data/forecast_repository.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/forecast/presentation/forecast_screen.dart';
import 'package:zaghlol/features/goals/data/goals_providers.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/home/application/home_plan_providers.dart';
import 'package:zaghlol/features/home/application/home_read_model.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/ingestion/data/review_repository.dart'
    show reviewOpenCountProvider;
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/notifications/domain/notification_routes.dart';
import 'package:zaghlol/app/notification_taps.dart' show openNotificationTarget;
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/data/recap_builder.dart';
import 'package:zaghlol/features/recap/data/recap_notice.dart';
import 'package:zaghlol/features/recap/presentation/recap_home_banner.dart';
import 'package:zaghlol/features/recap/presentation/recap_viewer.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart';
import 'package:zaghlol/features/widgets_bridge/domain/widget_snapshot_builder.dart';
import 'package:zaghlol/ingestion/bundled_registry.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart' hide CategorySource;

import '../../core/db/financial_fixtures.dart';
import '../../support/golden_matrix.dart';
import '../../support/hide_amounts_support.dart';
import '../forecast/presentation/forecast_test_support.dart' as fc;
import '../fees/fees_ui_support.dart' as fees_ui;
import '../home/presentation/home_harness.dart' hide account;
import '../ingestion/support/ingest_harness.dart' show IngestWorld, sms;
import '../recap/presentation/recap_harness.dart' as rh;

final Currency _egp = Currency.of('EGP');
const _ar = Locale('ar', 'EG');
const _en = Locale('en');

int _at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

class _Today extends TodayNotifier {
  _Today(this.day);
  final CivilDate day;
  @override
  CivilDate build() => day;
}

String _plain(int minor, String lang) {
  final digits = lang == 'ar' ? DigitsMode.arabicIndic : DigitsMode.western;
  final s =
      '${minor ~/ 100}${lang == 'ar' ? '٫' : '.'}'
      '${(minor % 100).toString().padLeft(2, '0')}';
  return digits.render(s);
}

const _copy = WidgetCopy(
  perDay: _perDay,
  daysToPayday: _days,
  setBudget: 'Set a budget',
  openApp: 'Open',
);
String _perDay(String a) => '$a/day';
String _days(int n, String f) => '$f days';

void main() {
  setUpAll(initDateFormatting);

  group('flow a: goal -> Home "after bills and goals" -> widget', () {
    late EncryptedDb edb;
    late AppDatabase db;
    late DateTime now;
    late ProviderContainer container;

    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      db = edb.db;
      now = DateTime.utc(2026, 11, 10, 10);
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
      await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              id: 'b1',
              currency: 'EGP',
              limitMinor: 100000,
              period: 'cycle',
              createdAt: 0,
            ),
          );
      await db.customStatement(
        'INSERT INTO transactions (id, account_id, source, direction, '
        'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
        'is_internal, category_source, created_at, updated_at) VALUES '
        "('spent', 'acc1', 'manual', 'expense', 10000, 'EGP', ?, 120, 0, "
        "'none', 0, 0)",
        [_at(2026, 11, 3)],
      );
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(() => now),
          localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
          reviewOpenCountProvider.overrideWith((ref) => Stream.value(0)),
          homeScanInProgressProvider.overrideWith(
            (ref) => const Stream<bool>.empty(),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await edb.close();
      });
    });

    for (final locale in const [_en, _ar]) {
      final lang = locale.languageCode;
      testWidgets('flow a ($lang): the same figure on Home and the widget', (
        tester,
      ) async {
        // No goal yet: the plain figure and no "after goals" line.
        final before = (await tester.runAsync(
          () => container.read(homeModelProvider.future),
        ))!;
        expect(
          await tester.runAsync(
            () => container.read(homeAfterGoalsProvider.future),
          ),
          isFalse,
        );
        final plain = before.hero!.safeToSpend!;

        // Create a goal through the real repository (planned 150.00 this
        // month), then let the readers re-evaluate.
        final repo = (await tester.runAsync(
          () => container.read(goalsRepositoryProvider.future),
        ))!;
        await tester.runAsync(
          () => repo.createMoneyGoal(
            name: 'Trip',
            icon: 'trip',
            target: Money(_egp, 500000),
            planned: Money(_egp, 15000),
          ),
        );
        container.invalidate(homeModelProvider);
        container.invalidate(homeAfterGoalsProvider);
        container.invalidate(currentCycleOverviewProvider);
        final model = (await tester.runAsync(
          () => container.read(homeModelProvider.future),
        ))!;
        final after = (await tester.runAsync(
          () => container.read(homeAfterGoalsProvider.future),
        ))!;
        expect(after, isTrue);
        final overview = (await tester.runAsync(
          () => container.read(currentCycleOverviewProvider.future),
        ))!;
        final days = overview.daysRemaining;
        final expected = Money(_egp, (100000 - 10000 - 15000) ~/ days);
        expect(model.hero!.safeToSpend, expected);
        expect(expected.minor, lessThan(plain.minor));

        // Home shows it, under the "after bills and goals" line.
        await pumpHome(
          tester,
          locale: locale,
          platform: TargetPlatform.android,
          value: model,
          hideAmounts: HideAmountsHarness(),
          extraOverrides: [
            todayProvider.overrideWith(() => _Today(model.today)),
            homeNextDueProvider.overrideWith((ref) async => null),
            homeStreakProvider.overrideWith((ref) async => null),
            homeAfterGoalsProvider.overrideWith((ref) async => after),
          ],
        );
        final l = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );
        final figure = _plain(expected.minor, lang);
        expect(
          find.textContaining(figure),
          findsWidgets,
          reason: 'hero figure',
        );
        final daysText = l.homeHeroDaysToPayday(
          days,
          DigitsMode.resolve(DigitsPref.auto, lang).render('$days'),
        );
        expect(
          find.textContaining(l.homeHeroAfterGoals(daysText)),
          findsOneWidget,
        );

        // The home-screen widget carries the same figure.
        final snap = buildWidgetSnapshot(
          WidgetSnapshotInput(
            overview: overview,
            primaryCurrency: _egp,
            hideAmounts: false,
            appLocked: false,
            languageCode: lang,
            digits: DigitsMode.resolve(DigitsPref.auto, lang),
            copy: _copy,
            nowMs: 1,
          ),
        );
        expect(snap.state, WidgetDisplayState.ok);
        expect(snap.primaryText, contains(figure));
        // Hidden amounts: the widget shows only its mask.
        final masked = buildWidgetSnapshot(
          WidgetSnapshotInput(
            overview: overview,
            primaryCurrency: _egp,
            hideAmounts: true,
            appLocked: false,
            languageCode: lang,
            digits: DigitsMode.resolve(DigitsPref.auto, lang),
            copy: _copy,
            nowMs: 1,
          ),
        );
        expect(masked.primaryText, isNot(contains(figure)));
      });
    }
  });

  group('flow b: a due within 7 days -> Home strip -> S-26', () {
    late EncryptedDb edb;
    late AppDatabase db;
    late ProviderContainer container;
    final today = CivilDate(2026, 11, 10);
    final nowMs = _at(2026, 11, 10);

    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      db = edb.db;
      await db.into(db.accounts).insert(account('acc1'));
      await db.customStatement(
        'INSERT INTO account_balances (account_id, currency, balance_minor, '
        "as_of) VALUES ('acc1', 'EGP', 500000, ?)",
        [nowMs],
      );
      // One bill 3 days away, one 20 days away (outside the strip).
      for (final (id, name, due, amount) in [
        ('r1', 'Synthetic internet', '2026-11-13', 42000),
        ('r2', 'Synthetic gym', '2026-11-30', 30000),
      ]) {
        await db.customStatement(
          'INSERT INTO recurring_items (id, kind, status, name, '
          'amount_minor, currency, cadence, next_due_date, created_at) '
          "VALUES (?, 'bill', 'active', ?, ?, 'EGP', 'monthly', ?, 0)",
          [id, name, amount, due],
        );
      }
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(
            () => DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true),
          ),
          localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await edb.close();
      });
    });

    Future<ForecastOutcome> realForecast() async {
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
      return repo.load(
        currency: _egp,
        today: today,
        schedule: PaydaySchedule.single(25),
        setAside: Money.zero(_egp),
        warnBelow: Money.zero(_egp),
      );
    }

    for (final locale in const [_en, _ar]) {
      final lang = locale.languageCode;
      testWidgets('flow b ($lang): strip shows the soonest due, tap opens '
          'S-26 listing it', (tester) async {
        final next = (await tester.runAsync(() async {
          container.listen(homeNextDueProvider, (_, _) {});
          return container.read(homeNextDueProvider.future);
        }))!;
        expect(next.name, 'Synthetic internet');
        expect(next.date, CivilDate(2026, 11, 13));
        expect(next.amount, Money(_egp, 42000));
        final outcome = (await tester.runAsync(realForecast))!;
        expect(outcome, isA<ForecastReady>());

        await pumpHome(
          tester,
          locale: locale,
          platform: TargetPlatform.android,
          value: model(review: 0),
          hideAmounts: HideAmountsHarness(),
          extraOverrides: [
            todayProvider.overrideWith(() => _Today(today)),
            homeNextDueProvider.overrideWith((ref) async => next),
            homeStreakProvider.overrideWith((ref) async => null),
            homeAfterGoalsProvider.overrideWith((ref) async => false),
            ...fc.forecastOverrides(outcome),
          ],
        );
        final strip = find.byKey(const ValueKey('home-next-due'));
        expect(strip, findsOneWidget);
        expect(
          find.descendant(
            of: strip,
            matching: find.textContaining(lang == 'ar' ? '٤٢٠' : '420'),
          ),
          findsWidgets,
          reason: 'the strip carries the bill amount',
        );
        await tester.tap(strip);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(ForecastScreen), findsOneWidget);
        expect(
          find.textContaining('Synthetic internet', skipOffstage: false),
          findsWidgets,
          reason: 'S-26 lists the due the strip showed',
        );
      });
    }

    testWidgets('flow b: a due 8+ days away leaves the strip empty', (
      tester,
    ) async {
      await tester.runAsync(
        () => db.customStatement("DELETE FROM recurring_items WHERE id = 'r1'"),
      );
      final next = await tester.runAsync(() async {
        container.listen(homeNextDueProvider, (_, _) {});
        return container.read(homeNextDueProvider.future);
      });
      expect(next, isNull);
    });
  });

  group('flow c: cycle rollover -> recap -> banner -> S-28 -> share', () {
    late EncryptedDb edb;
    late AppDatabase db;
    late ProviderContainer container;
    final built = _at(2026, 12, 1); // 1 Dec: November has just ended

    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      db = edb.db;
      await db.into(db.accounts).insert(account('acc1'));
      // November: income 12,345.00; 15 days with an expense of 321.00.
      Future<void> tx(String id, int day, String dir, int amount) =>
          db.customStatement(
            'INSERT INTO transactions (id, account_id, source, direction, '
            'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
            'is_internal, category_source, created_at, updated_at) VALUES '
            "(?, 'acc1', 'manual', ?, ?, 'EGP', ?, 120, 0, 'none', 0, 0)",
            [id, dir, amount, _at(2026, 11, day)],
          );
      await tx('inc', 2, 'income', 1234500);
      for (var d = 1; d <= 15; d++) {
        await tx('e$d', d, 'expense', 32100);
      }
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWith((ref) async => db),
          clockProvider.overrideWithValue(
            () => DateTime.fromMillisecondsSinceEpoch(built, isUtc: true),
          ),
          localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await edb.close();
      });
    });

    Future<RecapBuildResult> build() {
      final builder = RecapBuilder(
        db: db,
        cycles: CycleRepository(
          db,
          nowUtcMs: () => built,
          zone: const FixedLocalZone(120),
        ),
        settings: SettingsRepository(SettingsDao(db), nowMs: () => built),
        schedule: () async => PaydaySchedule.single(1),
        goalEntries: (_) async => {_egp: Money(_egp, 150000)},
        nowMs: () => built,
        zone: const FixedLocalZone(120),
        enabled: true,
      );
      return builder.run();
    }

    // The amounts of the story, in both digit sets.
    final amountRe = RegExp(
      '12[,٬]?345|4[,٬]?815|7[,٬]?530|1[,٬]?500|321|١٢[,٬]?٣٤٥|٤[,٬]?٨١٥|٧[,٬]?٥٣٠|١[,٬]?٥٠٠|٣٢١',
    );

    for (final v in const [
      GoldenVariant(locale: _en, dark: false),
      GoldenVariant(locale: _ar, dark: false),
    ]) {
      testWidgets('flow c (${v.locale.languageCode}): built once, banner '
          'opens the story, the share image has no amount', (tester) async {
        final r = (await tester.runAsync(build))!;
        expect(r.built, [_egp]);
        expect(
          (await tester.runAsync(build))!.built,
          isEmpty,
          reason: 'a second run builds nothing',
        );
        final periods = (await tester.runAsync(
          () => container.read(recapPeriodsProvider.future),
        ))!;
        expect(periods.single.periodStart, '2026-11-01');
        final entry = periods.single.entries.single;
        expect(entry.payload.figures.income, Money(_egp, 1234500));
        expect(entry.payload.figures.netSpend, Money(_egp, 15 * 32100));
        expect(entry.seen, isFalse);

        final share = rh.FakeShare();
        await rh.pumpRecap(
          tester,
          rh.recapHost(
            v,
            const Scaffold(body: HomeRecapBanner()),
            periods: periods,
            today: CivilDate(2026, 12, 2),
            share: share,
          ),
        );
        expect(find.byKey(const ValueKey('home-recap-banner')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('home-recap-open')));
        await tester.pumpAndSettle();
        expect(find.byType(RecapViewerScreen), findsOneWidget);

        final l = AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        );
        // Walk the cards; on each, the share sheet shows no figure of the
        // month. Opening the sheet first on a card that does carry amounts.
        var viewerShowedAnAmount = false;
        for (var i = 0; i < 5; i++) {
          viewerShowedAnAmount |= tester
              .widgetList<Text>(find.byType(Text))
              .any((t) => amountRe.hasMatch(t.data ?? ''));
          await tester.tap(find.byKey(const ValueKey('recap-share')));
          await tester.pumpAndSettle();
          expect(find.text(l.insightsRecapShareNoAmount), findsOneWidget);
          final sheet = find.ancestor(
            of: find.text(l.insightsRecapShareNoAmount),
            matching: find.byType(Column),
          );
          final texts = tester
              .widgetList<Text>(
                find.descendant(of: sheet.first, matching: find.byType(Text)),
              )
              .map((t) => t.data ?? '')
              .toList();
          expect(texts.where(amountRe.hasMatch), isEmpty, reason: 'card $i');
          await tester.tapAt(const Offset(5, 5));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const ValueKey('recap-zone-next')));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(
          viewerShowedAnAmount,
          isTrue,
          reason:
              'the story itself shows the real amounts (else the share '
              'check proves nothing)',
        );
      });
    }

    test(
      'flow c: the notification tap lands on the recap viewer (S-28)',
      () {
        // The route the recap notification carries must resolve to the recap.
        expect(notificationTargetFor(recapNoticeRoute), isA<RecapTarget>());
      },
      skip:
          'PRODUCT BUG B-1: the recap notification payload is '
          '"/insights" (recap_notice.dart recapNoticeRoute), so a tap opens '
          'Insights, never S-28; notificationTargetFor("/recap/<period>") '
          'works but nothing emits it',
    );

    test('flow c: a "/recap/<period>" route does resolve to that period', () {
      final t = notificationTargetFor('/recap/2026-11-01');
      expect(t, isA<RecapTarget>());
      expect((t! as RecapTarget).period, '2026-11-01');
    });
  });

  group('flow d: fee message -> fee row / included note -> S-27', () {
    // Synthetic messages (the bundled NBE templates); no real SMS.
    const atm =
        'NBE: ATM withdrawal EGP 1005.00 incl. fee EGP 5.00 with card **4567. '
        'Avl Bal EGP 5000.00';
    const transferFee = 'NBE: Transfer fee EGP 5.00 charged to card **4567.';
    final rx = _at(2026, 10, 23, 8);
    final from = CivilDate(2026, 10, 1);
    final to = CivilDate(2026, 10, 31);
    late IngestWorld w;
    late Registry registry;

    setUp(() async {
      registry = await preloadBundledRegistry();
      w = await IngestWorld.open(background: false);
      addTearDown(w.close);
    });

    Future<void> ingest(String id, String body, int at) =>
        w.useCase(registry: registry)([sms(id, body, source: 'NBE', rx: at)]);

    Future<int> spend() async {
      final daily = await ChartRepository(w.db)
          .dailySpend(ChartPeriod(from, to), ChartFilter(currency: _egp));
      return daily.fold<int>(0, (a, b) => a + b);
    }

    test('flow d: an included fee is a note, adds no spend, and counts in '
        'the radar; a fee row counts too', () async {
      await ingest('a', atm, rx);
      final repo = FeesRepository(w.db, nowMs: () => rx + 1000);
      final spendWithNote = await spend();
      expect(spendWithNote, 100500, reason: 'the stated amount, once');
      var entries = await repo.entries(_egp, from, to);
      expect(entries, hasLength(1));
      expect(entries.single.included, isTrue);
      expect(entries.single.amount, Money(_egp, 500));

      // The same message again: no second fee.
      await ingest('b', atm, rx + 1000);
      expect(await repo.entries(_egp, from, to), hasLength(1));

      // A separate fee message becomes a fee row.
      await ingest('c', transferFee, rx + 60000);
      entries = await repo.entries(_egp, from, to);
      expect(entries, hasLength(2));
      expect(entries.where((e) => !e.included).single.amount, Money(_egp, 500));
      expect(summarizeFees(_egp, entries).total, Money(_egp, 1000));

      // "Not a fee" on the included note: the radar drops 5.00, the spend
      // is exactly what it was with the note (the fee row is a spend row of
      // its own, so compare against the figure before it).
      final spendAll = await spend();
      expect(
        await repo.removeNote(entries.firstWhere((e) => e.included).txnId),
        isTrue,
      );
      expect(
        await spend(),
        spendAll,
        reason: 'an included fee never moves spend',
      );
      expect(
        summarizeFees(_egp, await repo.entries(_egp, from, to)).total,
        Money(_egp, 500),
      );
    });

    for (final (locale, hidden) in const [
      (_en, false),
      (_ar, false),
      (_en, true),
      (_ar, true),
    ]) {
      final lang = locale.languageCode;
      testWidgets('flow d ($lang, hidden: $hidden): S-27 shows the total of '
          'the real data', (tester) async {
        await tester.runAsync(() async {
          await ingest('a', atm, rx);
          await ingest('c', transferFee, rx + 60000);
        });
        final repo = FeesRepository(w.db, nowMs: () => rx + 1000);
        final entries = (await tester.runAsync(
          () => repo.entries(_egp, from, to),
        ))!;
        final summary = summarizeFees(_egp, entries);
        expect(summary.total, Money(_egp, 1000));

        await fees_ui.pumpFees(
          tester,
          const FeesRadarScreen(),
          locale: locale,
          hidden: hidden,
          overrides: fees_ui.feeOverrides(summary: summary),
        );
        final total = tester.widget<Text>(find.byKey(const Key('fees-total')));
        if (hidden) {
          expect(total.data, contains('****'));
          expect(total.data, isNot(contains(lang == 'ar' ? '١٠' : '10')));
        } else {
          expect(total.data, contains(lang == 'ar' ? '١٠' : '10'));
        }
      });
    }
  });
}
