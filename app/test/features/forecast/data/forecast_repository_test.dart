// T-388: the forecast read model on an encrypted database with synthetic
// rows. Local zone +02:00 (stored offset 120). Today is 2026-11-10 and the
// payday is the 25th, so the period is 25 Oct .. 24 Nov (horizon 15 days).

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/forecast/data/forecast_repository.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/salary/application/salary_service.dart'
    show ExpectedSalary;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
const dayMs = 86400000;

int at(int y, int m, int d) => DateTime.utc(y, m, d, 10).millisecondsSinceEpoch;

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late ForecastRepository repo;
  final today = CivilDate(2026, 11, 10);
  final nowMs = at(2026, 11, 10);
  final schedule = PaydaySchedule.single(25);

  SalaryPlan? plan;
  ExpectedSalary? expected;
  List<CertificatePayoutEvent> payouts = [];

  Future<ForecastOutcome> loadOutcome({
    Set<String> accounts = const {},
    Money? setAside,
    Money? warn,
    Currency? currency,
  }) => repo.load(
    currency: currency ?? egp,
    today: today,
    schedule: schedule,
    setAside: setAside ?? Money.zero(currency ?? egp),
    warnBelow: warn ?? Money.zero(currency ?? egp),
    accountIds: accounts,
  );

  Future<ForecastView?> load({
    Set<String> accounts = const {},
    Money? setAside,
    Money? warn,
    Currency? currency,
  }) => repo.loadView(
    currency: currency ?? egp,
    today: today,
    schedule: schedule,
    setAside: setAside ?? Money.zero(currency ?? egp),
    warnBelow: warn ?? Money.zero(currency ?? egp),
    accountIds: accounts,
  );

  Future<void> acct(
    String id, {
    String kind = 'account',
    bool hidden = false,
    String? last4,
    String? linkedTo,
    String currency = 'EGP',
  }) => db
      .into(db.accounts)
      .insert(
        account(id, kind: kind, last4: last4, currency: currency).copyWith(
          isHidden: Value(hidden ? 1 : 0),
          linkedAccountId: Value(linkedTo),
        ),
      );

  Future<void> balance(
    String id,
    int? minor, {
    int? asOf,
    String currency = 'EGP',
  }) => db
      .into(db.accountBalances)
      .insert(
        AccountBalancesCompanion.insert(
          accountId: id,
          currency: currency,
          balanceMinor: Value(minor),
          asOf: asOf ?? nowMs,
        ),
      );

  Future<void> spend(String id, CivilDate d, int amount, {String acc = 'a1'}) =>
      db
          .into(db.transactions)
          .insert(
            txn(
              id,
              accountId: acc,
              amountMinor: amount,
              occurredAt: d.epochDay * dayMs + 10 * 3600000,
            ).copyWith(occurredTzOffsetMin: const Value(120)),
          );

  Future<void> item(
    String id, {
    String kind = 'bill',
    int amount = 10000,
    String? next,
    String? acc,
    String cadence = 'monthly',
  }) => db
      .into(db.recurringItems)
      .insert(
        RecurringItemsCompanion.insert(
          id: id,
          kind: kind,
          status: 'active',
          name: 'Item $id',
          amountMinor: amount,
          currency: 'EGP',
          cadence: cadence,
          nextDueDate: Value(next),
          accountId: Value(acc),
          createdAt: t0,
        ),
      );

  Future<void> budget(int limit) => db
      .into(db.budgets)
      .insert(
        BudgetsCompanion.insert(
          id: 'b1',
          period: 'cycle',
          currency: 'EGP',
          limitMinor: limit,
          createdAt: t0,
        ),
      );

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    plan = null;
    expected = null;
    payouts = [];
    repo = ForecastRepository(
      db: db,
      charts: ChartRepository(db),
      cycles: CycleRepository(
        db,
        nowUtcMs: () => nowMs,
        zone: const FixedLocalZone(120),
      ),
      salaryPlan: () async => plan,
      expectedSalary: (_) async => expected,
      payouts: (from, to) async => payouts,
      nowUtcMs: () => nowMs,
    );
    await acct('a1', last4: '1111');
  });
  tearDown(() => edb.close());

  group('start', () {
    test('fresh balances are summed and flagged', () async {
      await acct('a2', last4: '2222');
      await balance('a1', 100000);
      await balance('a2', 50000, asOf: nowMs - 7 * dayMs);
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.balances);
      expect(v.start.minor, 150000);
    });

    test('stale balance falls back to the budget left and says so', () async {
      await balance('a1', 100000, asOf: nowMs - 8 * dayMs);
      await budget(500000);
      await spend('s1', CivilDate(2026, 11, 2), 120000);
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.budgetLeft);
      expect(v.start.minor, 380000);
    });

    test('an unknown balance among fresh ones falls back', () async {
      await acct('a2', last4: '2222');
      await balance('a1', 100000);
      await budget(70000);
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.budgetLeft);
      expect(v.start.minor, 70000);
    });

    test('no balance and no budget: nothing to start from', () async {
      final o = await loadOutcome();
      expect(o, isA<ForecastEmpty>());
      expect((o as ForecastEmpty).reason, ForecastEmptyReason.noStart);
    });

    test('a start but nothing coming: nothingComing', () async {
      await balance('a1', 100000);
      final o = await loadOutcome();
      expect(o, isA<ForecastEmpty>());
      expect((o as ForecastEmpty).reason, ForecastEmptyReason.nothingComing);
    });

    test('a start with a due is ready, not empty', () async {
      await balance('a1', 100000);
      await item('b', amount: 1000, next: '2026-11-15');
      expect(await loadOutcome(), isA<ForecastReady>());
    });

    test('hidden, credit and cash-without-balance are not counted', () async {
      await acct('h', hidden: true, last4: '3333');
      await acct('cc', kind: 'credit', last4: '4444');
      await acct('cash', kind: 'cash', last4: null);
      await balance('a1', 100000);
      await balance('h', 999999, asOf: nowMs - 30 * dayMs);
      await balance('cc', -5000, asOf: nowMs - 30 * dayMs);
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.balances);
      expect(v.start.minor, 100000);
    });

    test('card filter narrows the accounts', () async {
      await acct('a2', last4: '2222');
      await balance('a1', 100000);
      await balance('a2', 50000);
      expect((await load(accounts: {'a2'}))!.start.minor, 50000);
      expect((await load(accounts: {'a1', 'a2'}))!.start.minor, 150000);
    });

    test('a linked debit card stands for its account', () async {
      await acct('card', kind: 'debit', last4: '5555', linkedTo: 'a1');
      await balance('a1', 100000);
      expect((await load(accounts: {'card'}))!.start.minor, 100000);
      expect((await load())!.start.minor, 100000);
    });

    test('other currencies are not mixed in', () async {
      await balance('a1', 100000);
      await balance('a1', 777, currency: 'USD');
      expect((await load())!.start.minor, 100000);
      final u = (await load(currency: usd))!;
      expect(u.start.minor, 777);
      expect(u.start.currency, usd);
    });

    test('the set-aside is taken on day 0', () async {
      await balance('a1', 100000);
      final v = (await load(setAside: Money.fromStorage(30000, 'EGP')))!;
      expect(v.result.days.first.left.minor, 70000);
    });

    test('the warn threshold marks the tightest day', () async {
      await balance('a1', 1000);
      await item('b', amount: 5000, next: '2026-11-12');
      final v = (await load(warn: Money.fromStorage(0, 'EGP')))!;
      expect(v.result.belowThreshold, isTrue);
      expect(v.result.tightest.date, CivilDate(2026, 11, 12));
    });
  });

  group('dues', () {
    test('a due inside the horizon counts once; later ones do not', () async {
      await balance('a1', 100000);
      await item('b', amount: 25000, next: '2026-11-15');
      await item('far', amount: 999, next: '2026-11-30');
      final v = (await load())!;
      expect(v.result.dueItems.map((d) => d.id), ['due:b:2026-11-15']);
      expect(v.result.days[5].dues.minor, 25000);
    });

    test('a paid occurrence is not counted', () async {
      await balance('a1', 100000);
      await item('paid', amount: 25000, next: '2026-11-15');
      await item('open', amount: 1000, next: '2026-11-16');
      await db
          .into(db.recurringOccurrences)
          .insert(
            RecurringOccurrencesCompanion.insert(
              itemId: 'paid',
              dueDate: '2026-11-15',
              paidAt: Value(nowMs),
            ),
          );
      final v = (await load())!;
      expect(v.result.dueItems.map((d) => d.id), ['due:open:2026-11-16']);
    });

    test('a due on a hidden account is not counted (D-101)', () async {
      await acct('h', hidden: true, last4: '3333');
      await balance('a1', 100000);
      await item('mine', amount: 1000, next: '2026-11-12', acc: 'a1');
      await item('theirs', amount: 9000, next: '2026-11-12', acc: 'h');
      final v = (await load())!;
      expect(v.result.dueItems.map((d) => d.id), ['due:mine:2026-11-12']);
    });

    test('an overdue unpaid due lands on day 0 (T-405)', () async {
      await balance('a1', 100000);
      await item('late', amount: 7000, next: '2026-11-03');
      await item('lastmonth', amount: 3000, next: '2026-10-20');
      final v = (await load())!;
      expect(v.result.dueItems.map((d) => d.id).toSet(), {
        'due:late:2026-11-03',
        'due:lastmonth:2026-10-20',
        'due:lastmonth:2026-11-20',
      });
      expect(v.result.days[0].date, today);
      expect(v.result.days[0].dues.minor, 10000);
      expect(v.result.days[10].dues.minor, 3000); // the 20th, in time
      // FU-510: the screen can tell an overdue due from one that is in time.
      final late = v.result.dueItems.firstWhere(
        (d) => d.id == 'due:late:2026-11-03',
      );
      expect(late.overdue, isTrue);
      expect(late.originalDate, CivilDate(2026, 11, 3));
      expect(late.label, isNotNull);
      final inTime = v.result.dueItems.firstWhere(
        (d) => d.id == 'due:lastmonth:2026-11-20',
      );
      expect(inTime.overdue, isFalse);
      expect(inTime.originalDate, isNull);
    });

    test('an overdue due that is paid is not counted', () async {
      await balance('a1', 100000);
      await item('late', amount: 7000, next: '2026-11-03');
      await db
          .into(db.recurringOccurrences)
          .insert(
            RecurringOccurrencesCompanion.insert(
              itemId: 'late',
              dueDate: '2026-11-03',
              paidAt: Value(nowMs),
            ),
          );
      final v = (await load())!;
      expect(
        v.result.dueItems.where((d) => d.id.startsWith('due:late')),
        isEmpty,
      );
    });

    test('card due: counted with the balance start (T-405)', () async {
      await balance('a1', 100000);
      await item('card', kind: 'card_due', amount: 40000, next: '2026-11-14');
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.balances);
      expect(v.result.dueItems.map((d) => d.id), ['due:card:2026-11-14']);
    });

    test('card due: left out with the budget-left start (T-405)', () async {
      await budget(100000);
      await item('card', kind: 'card_due', amount: 40000, next: '2026-11-14');
      await item('bill', amount: 1000, next: '2026-11-15');
      final v = (await load())!;
      expect(v.startSource, ForecastStartSource.budgetLeft);
      expect(v.result.dueItems.map((d) => d.id), ['due:bill:2026-11-15']);
    });

    test('card filter keeps the dues of the filtered accounts', () async {
      await acct('a2', last4: '2222');
      await balance('a1', 100000);
      await balance('a2', 50000);
      await item('d1', amount: 1000, next: '2026-11-12', acc: 'a1');
      await item('d2', amount: 2000, next: '2026-11-13', acc: 'a2');
      final v = (await load(accounts: {'a2'}))!;
      expect(v.result.dueItems.map((d) => d.id), ['due:d2:2026-11-13']);
    });
  });

  group('income', () {
    test('salary on a coming payday inside the horizon', () async {
      await balance('a1', 100000);
      plan = SalaryPlan.tryCreate(
        amount: Money.fromStorage(900000, 'EGP'),
        day: 20,
      );
      final v = (await load())!;
      expect(v.result.incomeItems.map((i) => i.id), ['salary:2026-11-20']);
      expect(v.result.incomeItems.single.date, CivilDate(2026, 11, 20));
    });

    test('an open (late) payday lands today', () async {
      await balance('a1', 100000);
      plan = SalaryPlan.tryCreate(
        amount: Money.fromStorage(900000, 'EGP'),
        day: 8,
      );
      expected = ExpectedSalary(CivilDate(2026, 11, 8), plan!.amount, null);
      final v = (await load())!;
      expect(v.result.incomeItems.single.date, today);
      expect(v.result.days.first.income.minor, 900000);
    });

    test('a skipped coming payday is not expected', () async {
      await balance('a1', 100000);
      plan = SalaryPlan.tryCreate(
        amount: Money.fromStorage(900000, 'EGP'),
        day: 20,
      );
      await SettingsDao(db).write(
        Settings.salaryState.name,
        SalaryState(skipped: [CivilDate(2026, 11, 20)]).toJson(),
        at: nowMs,
      );
      expect((await load())!.result.incomeItems, isEmpty);
    });

    test('a salary of another currency or a hidden account is out', () async {
      await acct('h', hidden: true, last4: '3333');
      await balance('a1', 100000);
      plan = SalaryPlan.tryCreate(
        amount: Money.fromStorage(900000, 'EGP'),
        day: 20,
        accountId: 'h',
      );
      expect((await load())!.result.incomeItems, isEmpty);
      plan = SalaryPlan.tryCreate(
        amount: Money.fromStorage(900000, 'USD'),
        day: 20,
      );
      expect((await load())!.result.incomeItems, isEmpty);
    });

    test('certificate payouts: same currency and known amount only', () async {
      await balance('a1', 100000);
      payouts = [
        CertificatePayoutEvent(
          assetId: 'c1',
          date: CivilDate(2026, 11, 14),
          amount: Money.fromStorage(4000, 'EGP'),
          isMaturity: false,
        ),
        CertificatePayoutEvent(
          assetId: 'c2',
          date: CivilDate(2026, 11, 14),
          amount: null,
          isMaturity: true,
        ),
        CertificatePayoutEvent(
          assetId: 'c3',
          date: CivilDate(2026, 11, 14),
          amount: Money.fromStorage(5, 'USD'),
          isMaturity: false,
        ),
      ];
      final v = (await load())!;
      expect(v.result.incomeItems.map((i) => i.id), ['cert:c1:2026-11-14']);
      expect((await load(accounts: {'a1'}))!.result.incomeItems, isEmpty);
    });
  });

  group('everyday', () {
    Future<void> threePeriods({required int perDay}) async {
      // 25 Jul .. 24 Oct: 92 days; one row a day on a1.
      var d = CivilDate(2026, 7, 25);
      var i = 0;
      while (d <= CivilDate(2026, 10, 24)) {
        await spend('e$i', d, perDay);
        d = d.plusDays(1);
        i++;
      }
    }

    test('average of the last 3 full periods, floored', () async {
      await balance('a1', 100000);
      await threePeriods(perDay: 100);
      await spend('extra', CivilDate(2026, 9, 3), 50); // 9250 / 92
      final v = (await load())!;
      expect(v.everydaySource, EverydaySource.lastThreePeriods);
      expect(v.everydayPerDay.minor, (9200 + 50) ~/ 92);
    });

    test('recurring-matched and goal-assigned rows are left out', () async {
      await balance('a1', 100000);
      await threePeriods(perDay: 100);
      await spend('paid-bill', CivilDate(2026, 9, 3), 40000);
      await spend('goal-save', CivilDate(2026, 9, 4), 70000);
      // FU-522: an entry excludes its transaction only while it counts, so
      // the saved row sits in Savings, as a goal assignment leaves it.
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:savings',
              nameAr: 's',
              nameEn: 's',
              icon: 'x',
              color: '#000000',
              bucket: 'savings',
              sort: 0,
            ),
          );
      await db.customStatement(
        "UPDATE transactions SET category_id = 'sys:savings' WHERE id = 'goal-save'",
      );
      await item('b', next: '2026-12-01');
      await db
          .into(db.recurringOccurrences)
          .insert(
            RecurringOccurrencesCompanion.insert(
              itemId: 'b',
              dueDate: '2026-09-03',
              txnId: const Value('paid-bill'),
              paidAt: Value(nowMs),
            ),
          );
      await db
          .into(db.goals)
          .insert(
            GoalsCompanion.insert(
              id: 'g1',
              name: 'Trip',
              icon: 'flag',
              unit: 'money',
              currency: const Value('EGP'),
              targetMinor: const Value(1000000),
              status: 'active',
              createdAt: t0,
              updatedAt: t0,
            ),
          );
      await db
          .into(db.goalEntries)
          .insert(
            GoalEntriesCompanion.insert(
              id: 'ge1',
              goalId: 'g1',
              kind: 'txn',
              amountMinor: 70000,
              txnId: const Value('goal-save'),
              entryDate: '2026-09-04',
              createdAt: t0,
            ),
          );
      final v = (await load())!;
      expect(v.everydaySource, EverydaySource.lastThreePeriods);
      expect(v.everydayPerDay.minor, 100); // 9200 / 92, the two rows excluded
    });

    test('a hidden account and other currencies never count', () async {
      await acct('h', hidden: true, last4: '3333');
      await balance('a1', 100000);
      await threePeriods(perDay: 100);
      await spend('hid', CivilDate(2026, 9, 3), 90000, acc: 'h');
      final v = (await load())!;
      expect(v.everydayPerDay.minor, 100);
    });

    test('fewer than 3 full periods: the current pace', () async {
      await balance('a1', 100000);
      await spend('s1', CivilDate(2026, 11, 3), 3000);
      await spend('s2', CivilDate(2026, 10, 26), 600);
      final v = (await load())!;
      expect(v.everydaySource, EverydaySource.currentPace);
      // 25 Oct .. 10 Nov = 17 elapsed days; 3600 / 17 floored.
      expect(v.everydayPerDay.minor, 3600 ~/ 17);
    });

    test('cash payments are covered like in the charts', () async {
      await acct('cash', kind: 'cash', last4: null);
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:cash',
              nameAr: 'c',
              nameEn: 'c',
              icon: 'x',
              color: '#000000',
              bucket: 'needs',
              sort: 0,
            ),
          );
      await spend('wd', CivilDate(2026, 11, 3), 5000);
      await db.customStatement(
        "UPDATE transactions SET category_id = 'sys:cash' WHERE id = 'wd'",
      );
      await spend('pay1', CivilDate(2026, 11, 4), 3000, acc: 'cash');
      await spend('pay2', CivilDate(2026, 11, 5), 4000, acc: 'cash');
      final charts = ChartRepository(db);
      final p = ChartPeriod(CivilDate(2026, 11, 1), CivilDate(2026, 11, 9));
      final f = ChartFilter(currency: egp);
      final a = await charts.dailySpend(p, f);
      final b = await charts.dailyEverydaySpend(p, f);
      expect(b, a);
      // withdrawal 5000 counted; 3000 + 2000 of the payments covered
      expect(b.fold<int>(0, (x, y) => x + y), 5000 + 2000);
    });

    test('no data at all: everyday is zero', () async {
      await balance('a1', 100000);
      final v = (await load())!;
      expect(v.everydayPerDay.minor, 0);
      expect(v.result.days.length, 15);
      expect(v.result.days.last.date, CivilDate(2026, 11, 24));
    });

    test('series equals the brute-force day loop', () async {
      await balance('a1', 100000);
      await spend('s1', CivilDate(2026, 11, 3), 1700);
      await item('b', amount: 25000, next: '2026-11-15');
      final v = (await load(setAside: Money.fromStorage(1000, 'EGP')))!;
      final ev = 1700 ~/ 17;
      var left = 100000 - 1000;
      for (var i = 0; i < v.result.days.length; i++) {
        if (i > 0) left -= ev;
        if (i == 5) left -= 25000;
        expect(v.result.days[i].left.minor, left);
      }
    });
  });
}
