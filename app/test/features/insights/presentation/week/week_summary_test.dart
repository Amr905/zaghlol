// The weekly summary screen: the week it opens on, its figures (from a real
// database, so they match the notification), the Overview row, and the
// empty / hidden / RTL states. Synthetic data.

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart'
    show TodayNotifier, todayProvider;
import 'package:zaghlol/features/insights/application/week_summary_providers.dart';
import 'package:zaghlol/features/notifications/application/weekly_summary_alert.dart'
    show WeeklySummaryAlert;
import 'package:zaghlol/features/notifications/data/notification_service.dart';
import 'package:zaghlol/features/notifications/domain/notification_types.dart';
import 'package:zaghlol/features/notifications/domain/quiet_hours.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/insights/domain/week_summary.dart';
import 'package:zaghlol/features/insights/presentation/v2/insights_v2_screen.dart';
import 'package:zaghlol/features/insights/presentation/week/week_summary_screen.dart';
import 'package:zaghlol/features/transactions/presentation/list/transactions_list_screen.dart';
import 'package:zaghlol/features/transactions/presentation/list/txn_list_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../../core/db/financial_fixtures.dart';
import '../../../../support/hide_amounts_support.dart';
import '../v2/v2_test_support.dart';

WeekSummary _week(Currency c, int major, {int covered = 0}) => WeekSummary(
  donut: CategoryDonut(
    total: Money(c, major * 100),
    coveredEarlier: Money(c, covered),
    slices: [
      CategorySlice(
        categoryId: 'food',
        amount: Money(c, major * 100),
        shareBp: 10000,
        count: 2,
      ),
    ],
  ),
  daily: [0, major * 60, 0, 0, major * 40, 0, 0],
  previousSpent: Money(c, major * 50),
);

class _MovingToday extends TodayNotifier {
  @override
  CivilDate build() => chartsToday;
  void move(CivilDate d) => state = d;
}

class _NoGateway implements NotificationGateway {
  @override
  Future<void> show(PlatformNotification n) async {}
  @override
  Future<void> schedule(PlatformNotification n) async {}
  @override
  Future<void> cancelScheduled() async {}
  @override
  Future<void> cancel(int id) async {}
}

void main() {
  group('which week', () {
    test('the Friday on or before a day', () {
      final friday = CivilDate(2026, 11, 13);
      expect(summaryFridayOn(friday), friday);
      expect(summaryFridayOn(CivilDate(2026, 11, 14)), friday);
      expect(summaryFridayOn(CivilDate(2026, 11, 19)), friday);
      expect(summaryFridayOn(CivilDate(2026, 11, 12)), CivilDate(2026, 11, 6));
    });

    test('a route day is kept, clamped and never trusted', () {
      final today = CivilDate(2026, 11, 18);
      final latest = CivilDate(2026, 11, 13);
      expect(summaryFridayFor(null, today), latest);
      expect(summaryFridayFor('2026-11-06', today), CivilDate(2026, 11, 6));
      expect(summaryFridayFor('2030-01-04', today), latest);
      expect(summaryFridayFor('2026-99-99', today), latest);
    });
  });

  test('figures come from the seven days, one entry per currency', () async {
    final db = AppDatabase(NativeDatabase.memory(), validateSchema: false);
    addTearDown(db.close);
    await AccountsDao(db).insert(account('acc1'));
    Future<void> add(String id, int day, int minor, [String cur = 'EGP']) =>
        TransactionsDao(db).insert(
          txn(
            id,
            amountMinor: minor,
            currency: cur,
            merchantNorm: 'shop',
            occurredAt: DateTime.utc(2026, 11, day, 12).millisecondsSinceEpoch,
          ),
        );
    await add('before', 5, 1000);
    await add('first', 6, 2000);
    await add('last', 12, 3000);
    await add('after', 13, 4000);
    await add('usd', 7, 700, 'USD');
    final c = ProviderContainer(
      overrides: [
        chartRepositoryProvider.overrideWith(
          (ref) async => ChartRepository(db),
        ),
      ],
    );
    addTearDown(c.dispose);
    final period = weeklySummaryPeriod(CivilDate(2026, 11, 13));
    c.listen(weekSummaryProvider(period), (_, _) {});
    final list = await c.read(weekSummaryProvider(period).future);
    final e = list.firstWhere((w) => w.spent.currency.code == 'EGP');
    final u = list.firstWhere((w) => w.spent.currency.code == 'USD');
    expect(list, hasLength(2));
    expect(e.spent.minor, 5000);
    expect(e.daily, [2000, 0, 0, 0, 0, 0, 3000]);
    expect(e.previousSpent.minor, 1000);
    expect(u.spent.minor, 700);

    // The notification quotes the same figures from the same database.
    final quoted = <String, int>{};
    await WeeklySummaryAlert.over(
      ChartRepository(db),
      notifications: NotificationService(
        gateway: _NoGateway(),
        now: () => DateTime(2026, 11, 13, 12),
        loadPrefs: () async => NotificationPrefs(
          typeEnabled: (_) => true,
          quietHours: const QuietHours(enabled: false, startMin: 0, endMin: 0),
          hideAmounts: false,
        ),
        markFired: ({
          required kind,
          required subjectId,
          required periodKey,
          required threshold,
          required at,
        }) async => true,
        unmarkFired: ({
          required kind,
          required subjectId,
          required periodKey,
          required threshold,
        }) async {},
      ),
      text: (spent, _) {
        quoted[spent.currency.code] = spent.minor;
        return (title: 't', body: 'b', redactedTitle: 't', redactedBody: 'b');
      },
    ).run(CivilDate(2026, 11, 13));
    expect(quoted, {
      for (final w in list) w.spent.currency.code: w.spent.minor,
    });
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Locale locale = const Locale('en'),
    List<WeekSummary>? weeks,
    bool hidden = false,
    double scale = 1,
  }) async {
    await initDateFormatting();
    await tester.binding.setSurfaceSize(const Size(360, 3600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      harness(
        child,
        locale: locale,
        scale: scale,
        hideAmounts: hidden ? HideAmountsHarness(hidden: true) : null,
        overrides: [
          ...v2Overrides(),
          weekSummaryProvider.overrideWith(
            (ref, p) async => weeks ?? [_week(egp, 5000)],
          ),
          weekSummaryFirstDayProvider.overrideWith(
            (ref) async => CivilDate(2026, 1, 1),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the Overview row opens the summary', (tester) async {
    await pump(tester, const ChartsV2Screen());
    await tester.tap(find.byKey(const Key('week-summary-row')));
    await tester.pumpAndSettle();
    expect(find.byType(WeekSummaryScreen), findsOneWidget);
    expect(find.byKey(const Key('week-spent-EGP')), findsOneWidget);
    expect(find.textContaining('5,000'), findsWidgets);
  });

  testWidgets('opens the asked week; next stops at the newest', (tester) async {
    await pump(tester, const WeekSummaryScreen(day: '2026-10-30'));
    String range() =>
        tester.widget<Text>(find.byKey(const Key('week-range'))).data!;
    bool nextOn() =>
        tester
            .widget<IconButton>(find.byKey(const Key('week-next')))
            .onPressed !=
        null;
    final asked = range();
    expect(asked, contains('23'));
    expect(asked, contains('29'));
    for (var i = 0; i < 20 && nextOn(); i++) {
      await tester.tap(find.byKey(const Key('week-next')));
      await tester.pumpAndSettle();
    }
    expect(nextOn(), isFalse);
    expect(range(), isNot(asked));
    await tester.tap(find.byKey(const Key('week-prev')));
    await tester.pumpAndSettle();
    expect(nextOn(), isTrue);
  });

  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    testWidgets('two currencies, large text, no overflow $locale', (
      tester,
    ) async {
      await pump(
        tester,
        const WeekSummaryScreen(),
        locale: locale,
        scale: 1.6,
        weeks: [_week(egp, 5000), _week(Currency.of('USD'), 120)],
      );
      expect(find.byKey(const Key('week-spent-EGP')), findsOneWidget);
      expect(find.byKey(const Key('week-spent-USD')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a category opens its transactions', (tester) async {
    await pump(tester, const WeekSummaryScreen());
    await tester.tap(find.byKey(const Key('cat-amount-food')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final list = tester.widget<TransactionsListScreen>(
      find.byType(TransactionsListScreen),
    );
    expect(list.header, isNotNull);
    final f = ProviderScope.containerOf(
      tester.element(find.byType(TransactionsListScreen)),
    ).read(txnListFilterProvider);
    expect(f.categoryIds, {'food'});
    expect(f.customTo!.difference(f.customFrom!), 6);
  });

  for (final locale in const [Locale('ar', 'EG'), Locale('en')]) {
    testWidgets('arrows are left to the icon to mirror $locale', (
      tester,
    ) async {
      IconData? icon(String key) => tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byType(Icon),
            ),
          )
          .icon;
      await pump(tester, const WeekSummaryScreen(), locale: locale);
      expect(icon('week-prev'), Icons.chevron_left);
      expect(icon('week-next'), Icons.chevron_right);
      await pump(
        tester,
        const Scaffold(body: WeekSummaryRow()),
        locale: locale,
      );
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsNothing);
    });
  }

  testWidgets('a tap handled before "today" catches up ends on its week', (
    tester,
  ) async {
    // The app still believes it is [chartsToday]; the notification is from
    // the Friday after it.
    final friday = summaryFridayOn(chartsToday).plusDays(7);
    await pump(
      tester,
      ProviderScope(
        overrides: [todayProvider.overrideWith(_MovingToday.new)],
        child: WeekSummaryScreen(day: friday.toIso()),
      ),
    );
    String range() =>
        tester.widget<Text>(find.byKey(const Key('week-range'))).data!;
    final stale = range();
    final today = ProviderScope.containerOf(
      tester.element(find.byType(WeekSummaryScreen)),
    ).read(todayProvider.notifier) as _MovingToday;
    today.move(friday);
    await tester.pumpAndSettle();
    expect(range(), isNot(stale));
    expect(range(), contains('${friday.plusDays(-1).day}'));
  });

  testWidgets('cash covered earlier is explained', (tester) async {
    await pump(
      tester,
      const WeekSummaryScreen(),
      weeks: [_week(egp, 5000, covered: 30000)],
    );
    expect(find.byKey(const Key('week-covered-EGP')), findsOneWidget);
  });

  testWidgets('no covered cash, no note', (tester) async {
    await pump(tester, const WeekSummaryScreen(), weeks: [_week(egp, 5000)]);
    expect(find.byKey(const Key('week-covered-EGP')), findsNothing);
  });

  testWidgets('an empty week says so', (tester) async {
    await pump(tester, const WeekSummaryScreen(), weeks: const []);
    expect(find.text('No spending in this week.'), findsOneWidget);
  });

  testWidgets('hidden amounts show no figure', (tester) async {
    await pump(tester, const WeekSummaryScreen(), hidden: true);
    expect(find.textContaining('5,000'), findsNothing);
    expect(find.textContaining('2,500'), findsNothing);
    expect(find.textContaining('****'), findsWidgets);
    for (final figure in ['5,000', '3,000', '2,500', '2,000']) {
      expect(find.bySemanticsLabel(RegExp(figure)), findsNothing);
    }
    expect(find.bySemanticsLabel(RegExp('hidden')), findsWidgets);
  });
}
