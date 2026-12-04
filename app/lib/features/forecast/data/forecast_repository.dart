// T-388 (D-103, plan-ahead §3.3): the forecast read model. Reads the known
// starting amount, the dues, the expected income and the everyday figure of
// one currency and hands them to the pure `buildForecast`.
//
// - Hidden ("not mine") accounts are never counted (D-101).
// - A balance is used only when every counted account has a known one at most
//   7 days old (A-72); otherwise the start is the period's budget left and
//   the view says so (FR-FCST-05).
// - A due is never also in the everyday figure (BR-FCST-03): transactions
//   linked to a recurring occurrence or assigned to a goal are left out of it.
// - Integer minor units of one currency; nothing here logs (amounts, names
//   and ids stay out of every message).

import 'package:drift/drift.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart' hide Settings;
import '../../../core/db/daos/accounts_dao.dart' show linkedCardsOf;
import '../../../core/db/daos/settings_dao.dart';
import '../../../core/settings/settings_keys.dart';
import '../../budget/data/cycle_repository.dart';
import '../../insights/data/chart_repository.dart';
import '../../insights/domain/chart_models.dart';
import '../../insights/domain/pace.dart';
import '../../salary/application/salary_service.dart' show ExpectedSalary;
import '../domain/forecast_rules.dart';
import '../domain/forecast_view.dart';

/// The expected-salary and certificate sources, as functions so the sources
/// keep their own behaviour and tests can stand in for them.
typedef SalaryPlanReader = Future<SalaryPlan?> Function();
typedef ExpectedSalaryReader = Future<ExpectedSalary?> Function(
  CivilDate today,
);
typedef PayoutReader = Future<List<CertificatePayoutEvent>> Function(
  CivilDate from,
  CivilDate to,
);

class ForecastRepository {
  ForecastRepository({
    required this._db,
    required this._charts,
    required this._cycles,
    required this._salaryPlan,
    required this._expectedSalary,
    required this._payouts,
    required this._nowUtcMs,
  });

  final AppDatabase _db;
  final ChartRepository _charts;
  final CycleRepository _cycles;
  final SalaryPlanReader _salaryPlan;
  final ExpectedSalaryReader _expectedSalary;
  final PayoutReader _payouts;
  final int Function() _nowUtcMs;

  /// The forecast of [currency] from [today] to the end of the current
  /// period (at most 35 days). [accountIds]: the card filter (empty = all).
  /// [ForecastEmpty] when there is no starting point (no fresh balance and no
  /// budget in this currency) or nothing to project.
  Future<ForecastOutcome> load({
    required Currency currency,
    required CivilDate today,
    required PaydaySchedule schedule,
    required Money setAside,
    required Money warnBelow,
    Set<String> accountIds = const {},
  }) async {
    final view = await loadView(
      currency: currency,
      today: today,
      schedule: schedule,
      setAside: setAside,
      warnBelow: warnBelow,
      accountIds: accountIds,
    );
    if (view == null) return const ForecastEmpty(ForecastEmptyReason.noStart);
    final r = view.result;
    if (r.dueItems.isEmpty &&
        r.incomeItems.isEmpty &&
        view.everydayPerDay.isZero) {
      return const ForecastEmpty(ForecastEmptyReason.nothingComing);
    }
    return ForecastReady(view);
  }

  /// The view itself; null when there is no starting point.
  Future<ForecastView?> loadView({
    required Currency currency,
    required CivilDate today,
    required PaydaySchedule schedule,
    required Money setAside,
    required Money warnBelow,
    Set<String> accountIds = const {},
  }) async {
    final cycle = schedule.cycleOn(today);
    final last = forecastLastDay(today, cycle.end);
    final filter = ChartFilter(currency: currency, accountIds: accountIds);

    var startSource = ForecastStartSource.balances;
    var start = await _freshStart(currency, accountIds);
    if (start == null) {
      startSource = ForecastStartSource.budgetLeft;
      start = await _budgetLeft(currency, cycle, accountIds);
      if (start == null) return null;
    }

    // A card's payment is counted only with a real-balance start: with the
    // budget-left start the card's purchases are already in the month's spend.
    final dues = await _dues(
      today,
      last,
      filter,
      includeCardDue: startSource == ForecastStartSource.balances,
    );
    final incomes = [
      ...await _salary(currency, today, last, accountIds),
      ...await _certificates(currency, today, last, accountIds),
    ];
    final (everydayMinor, everydaySource) = await _everyday(
      cycle,
      today,
      schedule,
      filter,
    );
    final everyday = Money.fromStorage(everydayMinor, currency.code);

    final result = buildForecast(
      start: start,
      today: today,
      lastDay: last,
      dues: dues,
      incomes: incomes,
      setAside: setAside,
      everydayPerDay: everyday,
      warnBelow: warnBelow,
    );
    return ForecastView(
      result: result,
      start: start,
      startSource: startSource,
      everydayPerDay: everyday,
      everydaySource: everydaySource,
      setAside: setAside,
      warnBelow: warnBelow,
      today: today,
      lastDay: last,
    );
  }

  // ------------------------------------------------------------- start

  /// The sum of the fresh balances of the counted accounts, or null.
  ///
  /// Counted: live, not hidden, asset kinds, not a debit card linked to an
  /// account (its balance sits on the target; a card in [accountIds] stands
  /// for its target). An account counts when it has a balance row in
  /// [currency], or (not cash) its default currency is [currency]: one
  /// without a known balance makes the whole start unknown.
  Future<Money?> _freshStart(Currency currency, Set<String> accountIds) async {
    final live = await (_db.select(
      _db.accounts,
    )..where((a) => a.mergedIntoId.isNull())).get();
    final linkedCards = {for (final v in linkedCardsOf(live).values) ...v};
    final targetOf = {
      for (final a in live)
        if (linkedCards.contains(a.id)) a.id: a.linkedAccountId!,
    };
    final wanted = {for (final id in accountIds) targetOf[id] ?? id};
    final rows = await _db.select(_db.accountBalances).get();
    final byAccount = <String, AccountBalanceRow>{
      for (final r in rows)
        if (r.currency == currency.code) r.accountId: r,
    };
    final balances = <ForecastBalance>[];
    for (final a in live) {
      if (a.isHidden != 0 || linkedCards.contains(a.id)) continue;
      if (a.kind == 'credit' || a.kind == 'bnpl') continue;
      if (wanted.isNotEmpty && !wanted.contains(a.id)) continue;
      final row = byAccount[a.id];
      final counts =
          row != null ||
          (a.kind != 'cash' && a.defaultCurrency == currency.code);
      if (!counts) continue;
      balances.add(
        ForecastBalance(minor: row?.balanceMinor, asOfUtcMs: row?.asOf),
      );
    }
    return freshBalanceStart(balances, currency, _nowUtcMs());
  }

  /// The period's budget left (budget basis minus spend); null without a
  /// budget in [currency].
  Future<Money?> _budgetLeft(
    Currency currency,
    Cycle cycle,
    Set<String> accountIds,
  ) async {
    final budget = (await _cycles.cycleBudgets())[currency];
    if (budget == null || budget.minor == 0) return null;
    final totals = await _cycles.totals(cycle, accounts: accountIds);
    final spend = totals[currency]?.spend ?? Money.zero(currency);
    return budget - spend;
  }

  // -------------------------------------------------------------- dues

  Future<List<ForecastItem>> _dues(
    CivilDate today,
    CivilDate last,
    ChartFilter filter, {
    required bool includeCardDue,
  }) async {
    final listed = await _charts.forecastDues(
      today,
      last,
      filter,
      includeCardDue: includeCardDue,
    );
    if (listed.isEmpty) return const [];
    var from = today;
    for (final d in listed) {
      if (d.date < from) from = d.date;
    }
    final paid = await _paidOccurrences(from, last);
    // The recurring data has no "amount varies" marker (one fixed
    // `amount_minor` per item), so no due is flagged `estimated` (T-405).
    return [
      for (final d in listed)
        if (!paid.contains('${d.itemId}|${d.date.toIso()}'))
          ForecastItem(
            id: 'due:${d.itemId}:${d.date.toIso()}',
            // An overdue unpaid due is still owed: it lands on day 0.
            date: d.date < today ? today : d.date,
            amount: d.amount,
            label: d.name,
            originalDate: d.date < today ? d.date : null,
          ),
    ];
  }

  /// `itemId|date` of occurrences already paid or tied to a transaction.
  Future<Set<String>> _paidOccurrences(CivilDate from, CivilDate to) async {
    final rows =
        await (_db.select(_db.recurringOccurrences)..where(
              (o) =>
                  o.dueDate.isBetweenValues(from.toIso(), to.toIso()) &
                  (o.paidAt.isNotNull() | o.txnId.isNotNull()),
            ))
            .get();
    return {for (final o in rows) '${o.itemId}|${o.dueDate}'};
  }

  // ------------------------------------------------------------ income

  Future<Set<String>> _hiddenAccountIds() async => {
    for (final a in await (_db.select(
      _db.accounts,
    )..where((a) => a.isHidden.equals(1))).get())
      a.id,
  };

  Future<List<ForecastItem>> _salary(
    Currency currency,
    CivilDate today,
    CivilDate last,
    Set<String> accountIds,
  ) async {
    final plan = await _salaryPlan();
    if (plan == null || plan.currency != currency) return const [];
    final account = plan.accountId;
    if (accountIds.isNotEmpty &&
        (account == null || !accountIds.contains(account))) {
      return const [];
    }
    if (account != null && (await _hiddenAccountIds()).contains(account)) {
      return const [];
    }
    final out = <ForecastItem>[];
    ForecastItem item(CivilDate payday, CivilDate on) => ForecastItem(
      id: 'salary:${payday.toIso()}',
      date: on,
      amount: plan.amount,
    );
    // The open payday (due now or late, not yet arrived) lands today.
    final open = await _expectedSalary(today);
    if (open != null) out.add(item(open.payday, today));
    var next = salaryNextPayday(salaryLatestPayday(today, plan.day), plan.day);
    while (next <= last) {
      if (next >= today && !await _salaryResolved(next)) {
        out.add(item(next, next));
      }
      next = salaryNextPayday(next, plan.day);
    }
    return out;
  }

  /// The payday was skipped, or a live income is already tied to it (the
  /// salary arrived early, inside its window): it is not expected again.
  Future<bool> _salaryResolved(CivilDate payday) async {
    final state = Settings.salaryState.parse(
      await SettingsDao(_db).read(Settings.salaryState.name),
    );
    if (state.isSkipped(payday)) return true;
    for (final e in state.entries) {
      if (e.anchor != payday) continue;
      final live = await _db
          .customSelect(
            'SELECT 1 AS x FROM transactions WHERE id = ?1 '
            "AND deleted_at IS NULL AND status = 'posted' "
            "AND direction IN ('income', 'transfer_in') AND is_internal = 0",
            variables: [Variable.withString(e.txnId)],
            readsFrom: {_db.transactions},
          )
          .getSingleOrNull();
      if (live != null) return true;
    }
    return false;
  }

  Future<List<ForecastItem>> _certificates(
    Currency currency,
    CivilDate today,
    CivilDate last,
    Set<String> accountIds,
  ) async {
    // A certificate has no account: a card filter leaves it out.
    if (accountIds.isNotEmpty) return const [];
    return [
      for (final e in await _payouts(today, last))
        if (e.amount != null && e.amount!.currency == currency)
          ForecastItem(
            id: 'cert:${e.assetId}:${e.date.toIso()}',
            date: e.date,
            amount: e.amount!,
          ),
    ];
  }

  // ---------------------------------------------------------- everyday

  Future<(int, EverydaySource)> _everyday(
    Cycle cycle,
    CivilDate today,
    PaydaySchedule schedule,
    ChartFilter filter,
  ) async {
    final previous = <Cycle>[];
    var c = cycle;
    for (var i = 0; i < forecastEverydayPeriods; i++) {
      c = schedule.before(c);
      previous.add(c);
    }
    final full = await _charts.hasDataOnOrBefore(
      previous.last.start,
      filter.currency,
    );
    if (full) {
      // The three cycles are contiguous: one query over their span.
      final span = ChartPeriod(previous.last.start, previous.first.end);
      final daily = await _charts.dailyEverydaySpend(span, filter);
      var total = 0;
      for (final v in daily) {
        total += v;
      }
      return (
        everydayFloor(total, daily.length),
        EverydaySource.lastThreePeriods,
      );
    }
    final daily = await _charts.dailyEverydaySpend(
      ChartPeriod.cycle(cycle),
      filter,
    );
    final pace = computePace(
      dailyThis: daily,
      dailyPrev: const [],
      periodDays: cycle.length,
      elapsedDays: today.difference(cycle.start) + 1,
      closed: false,
    );
    return (
      everydayFloor(pace.spent, pace.elapsedDays),
      EverydaySource.currentPace,
    );
  }
}
