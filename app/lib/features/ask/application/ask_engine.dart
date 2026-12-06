// T-110: Ask Zaghlol, fully offline (D-06, FR-CHAT-01/03/04/05). Parses a
// question with the pure grammar in `zaghlol_parsing`, turns the slots into
// a query plan and answers through the T-105 chart repository (plus the
// accounts and cycle budgets for balance and budget questions). One figure
// per currency; a question that is not understood gets a fallback with
// example chips and never a number. Nothing here logs: no question, name or
// amount leaves this class except inside the returned answer.

import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../accounts/domain/account.dart';
import '../../forecast/domain/forecast_view.dart';
import '../../insights/data/chart_repository.dart';
import '../../insights/domain/chart_models.dart';
import '../../insights/domain/chart_rules.dart';
import '../domain/ask_models.dart';
import '../domain/ask_period.dart';
import '../domain/roast_picker.dart';

/// Reads what the answers need besides the chart queries.
typedef AccountsSource = Future<List<AccountWithBalances>> Function();
typedef BudgetsSource = Future<Map<Currency, Money>> Function();
typedef ScheduleSource = Future<PaydaySchedule> Function();
typedef EntitiesSource = Future<AskEntities> Function();

/// T-398: the plan-ahead read models, built from the goals, fees and forecast
/// repositories. All three run on the phone; nothing in them is sent.
typedef GoalsSource = Future<List<AskGoalFigure>> Function();
typedef FeesSource = Future<List<AskFeesFigure>> Function(
  ChartPeriod period,
  Currency? asked,
);
typedef ForecastSource = Future<ForecastOutcome> Function(Currency currency);

/// Longest list of goals one answer shows.
const int askMaxGoalLines = 8;

/// Dues within this many days are "upcoming".
const int askDuesWindowDays = 30;

/// Default length of the top-merchants list.
const int askDefaultTop = 5;

class AskEngine {
  AskEngine({
    required this.charts,
    required this.accounts,
    required this.cycleBudgets,
    required this.schedule,
    required this.entities,
    required this.today,
    this.goals,
    this.fees,
    this.forecast,
    this.goalsEnabled = _on,
    this.forecastEnabled = _on,
  });

  static bool _on() => true;

  /// T-398. A null source reads as "not available" (the normal "can't
  /// answer that yet" reply, never the online helper).
  final GoalsSource? goals;
  final FeesSource? fees;
  final ForecastSource? forecast;

  /// The local gates (`GoalsGate`, `ForecastGate`).
  final bool Function() goalsEnabled;
  final bool Function() forecastEnabled;

  final ChartRepository charts;
  final AccountsSource accounts;
  final BudgetsSource cycleBudgets;
  final ScheduleSource schedule;
  final EntitiesSource entities;
  final CivilDate Function() today;

  /// Answers [question]. Never throws: a database failure is
  /// [AskUnavailableAnswer]; an unknown question is [AskFallbackAnswer].
  Future<AskAnswer> ask(
    String question, {
    int roastSeed = 0,
    Set<RoastKind> recentRoasts = const {},
  }) async {
    try {
      final ents = await entities();
      final parsed = parseAskQuestion(question, entities: ents);
      return switch (parsed) {
        AskUnrecognized(:final reason) => AskFallbackAnswer(
          reason,
          askFallbackChips,
        ),
        AskUnderstood(:final intent, :final slots) => await _answer(
          intent,
          slots,
          ents,
          roastSeed,
          recentRoasts,
        ),
      };
    } on Object {
      // Errors (StateError, TypeError...) too: ask never throws (FU-157a).
      return const AskUnavailableAnswer();
    }
  }

  /// Answers a tapped chip without parsing text (FR-CHAT-05).
  Future<AskAnswer> askChip(
    AskChip chip, {
    String? goalId,
    int roastSeed = 0,
    Set<RoastKind> recentRoasts = const {},
  }) async {
    const month = AskPeriod(AskPeriodKind.month);
    const last = AskPeriod(AskPeriodKind.month, offset: -1);
    final (intent, slots) = switch (chip) {
      AskChip.spendThisMonth => (
        AskIntent.spend,
        const AskSlots(period: month),
      ),
      AskChip.spendLastMonth => (AskIntent.spend, const AskSlots(period: last)),
      AskChip.topMerchants => (
        AskIntent.topMerchants,
        const AskSlots(period: month),
      ),
      AskChip.biggestExpense => (
        AskIntent.biggestExpense,
        const AskSlots(period: month),
      ),
      AskChip.budgetLeft => (
        AskIntent.budgetRemaining,
        const AskSlots(period: AskPeriod(AskPeriodKind.cycle)),
      ),
      AskChip.balance => (AskIntent.accountBalance, const AskSlots()),
      AskChip.upcomingDues => (AskIntent.upcomingDues, const AskSlots()),
      AskChip.savings => (AskIntent.savings, const AskSlots(period: month)),
      AskChip.compareMonths => (
        AskIntent.comparePeriods,
        const AskSlots(period: month, compareWith: last),
      ),
      AskChip.roast => (AskIntent.roast, const AskSlots(period: month)),
      AskChip.goalLeft => (AskIntent.goalLeft, AskSlots(goalIds: {?goalId})),
      AskChip.feesPaid => (AskIntent.feesPaid, const AskSlots(period: month)),
      AskChip.tightestDay => (AskIntent.tightestDay, const AskSlots()),
    };
    try {
      return await _answer(
        intent,
        slots,
        AskEntities.none,
        roastSeed,
        recentRoasts,
      );
    } on Object {
      // Errors (StateError, TypeError...) too: ask never throws (FU-157a).
      return const AskUnavailableAnswer();
    }
  }

  // ------------------------------------------------------------ routing

  Future<AskAnswer> _answer(
    AskIntent intent,
    AskSlots s,
    AskEntities ents,
    int seed,
    Set<RoastKind> recent,
  ) async {
    final sched = await schedule();
    final now = today();
    final first = await charts.firstDataDay();
    ChartPeriod res(AskPeriod p) =>
        resolveAskPeriod(p, now, sched, firstDay: first);
    final period = res(s.period ?? const AskPeriod(AskPeriodKind.month));
    return switch (intent) {
      AskIntent.spend => _spend(s, period, ents),
      AskIntent.comparePeriods => _compare(
        s,
        period,
        res(s.compareWith ?? const AskPeriod(AskPeriodKind.month, offset: -1)),
        ents,
      ),
      AskIntent.topMerchants => _top(s, period),
      AskIntent.accountBalance => _balance(s, ents),
      AskIntent.budgetRemaining => _budget(s, period),
      AskIntent.upcomingDues => _dues(s, now),
      AskIntent.biggestExpense => _biggest(s, period, ents),
      AskIntent.savings => _savings(s, period),
      AskIntent.exchange => _exchange(s, period),
      AskIntent.roast => _roast(s, period, seed, recent),
      AskIntent.goalLeft => _goalLeft(s),
      AskIntent.feesPaid => _fees(s, period),
      AskIntent.tightestDay => _tightest(s, now),
      // T-408 stop-gap: answered on the phone with the "can't answer that
      // yet" text, never by the online helper. T-415 replaces these.
      AskIntent.paceDrivers ||
      AskIntent.monthEndLeft ||
      AskIntent.topSpendDay => _off(intent),
    };
  }

  // ------------------------------------------------------------ helpers

  ChartFilter _filter(Currency c, AskSlots s) =>
      ChartFilter(currency: c, accountIds: s.accountIds);

  Currency? _slotCurrency(AskSlots s) =>
      s.currencyCode == null ? null : Currency.tryOf(s.currencyCode!);

  /// Currencies with activity in [p] (or the one the user asked for), by
  /// code.
  Future<List<Currency>> _currencies(ChartPeriod p, AskSlots s) async {
    final asked = _slotCurrency(s);
    if (asked != null) return [asked];
    return charts.currenciesWithActivity(p, accountIds: s.accountIds);
  }

  AskTarget _target(AskSlots s) {
    if (s.merchantIds.isNotEmpty) return AskTarget.merchant;
    if (s.categoryId != null) return AskTarget.category;
    if (s.accountIds.isNotEmpty) return AskTarget.card;
    return AskTarget.everything;
  }

  String? _label(AskSlots s, AskEntities ents) {
    final list = s.merchantIds.isNotEmpty ? ents.merchants : ents.accounts;
    final ids = s.merchantIds.isNotEmpty ? s.merchantIds : s.accountIds;
    if (ids.isEmpty) return null;
    final names = <String>{
      for (final e in list)
        if (ids.contains(e.id) && e.names.isNotEmpty) e.names.first,
    }.toList()..sort();
    return names.isEmpty ? null : names.join(' / ');
  }

  /// Net spend of the slots' target in [c] over [p]; null when none.
  Future<Money?> _spendIn(ChartPeriod p, AskSlots s, Currency c) async {
    final f = _filter(c, s);
    if (s.merchantIds.isNotEmpty) {
      return (await charts.merchantSpend(p, f, s.merchantIds))?.amount;
    }
    final r = await charts.categoryDonut(p, f);
    if (r is! ChartReady<CategoryDonut>) return null;
    if (s.categoryId == null) return r.data.total;
    for (final slice in r.data.slices) {
      if (slice.categoryId == s.categoryId) return slice.amount;
    }
    return null;
  }

  // -------------------------------------------------------------- spend

  Future<AskAnswer> _spend(AskSlots s, ChartPeriod p, AskEntities ents) async {
    final figures = <Money>[];
    for (final c in await _currencies(p, s)) {
      final m = await _spendIn(p, s, c);
      if (m != null && m.isPositive) figures.add(m);
    }
    if (figures.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.spend,
        AskNoDataReason.noTransactions,
      );
    }
    return AskSpendAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      target: _target(s),
      categoryId: s.categoryId,
      targetLabel: _label(s, ents),
      figures: figures,
    );
  }

  Future<AskAnswer> _compare(
    AskSlots s,
    ChartPeriod a,
    ChartPeriod b,
    AskEntities ents,
  ) async {
    final span = ChartPeriod(
      a.from < b.from ? a.from : b.from,
      a.to > b.to ? a.to : b.to,
    );
    final figures = <AskCompareFigure>[];
    for (final c in await _currencies(span, s)) {
      final cur = await _spendIn(a, s, c) ?? Money(c, 0);
      final prev = await _spendIn(b, s, c) ?? Money(c, 0);
      if (cur.isZero && prev.isZero) continue;
      figures.add(
        AskCompareFigure(
          current: cur,
          previous: prev,
          deltaBp: deltaBp(cur.minor, prev.minor),
        ),
      );
    }
    if (figures.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.comparePeriods,
        AskNoDataReason.noTransactions,
      );
    }
    return AskCompareAnswer(
      current: a,
      previous: b,
      target: _target(s),
      categoryId: s.categoryId,
      targetLabel: _label(s, ents),
      figures: figures,
    );
  }

  // ------------------------------------------------------ top merchants

  Future<AskAnswer> _top(AskSlots s, ChartPeriod p) async {
    final lists = <List<MerchantSpend>>[];
    for (final c in await _currencies(p, s)) {
      final r = await charts.topMerchants(
        p,
        _filter(c, s),
        limit: s.limit ?? askDefaultTop,
      );
      if (r is ChartReady<List<MerchantSpend>>) lists.add(r.data);
    }
    if (lists.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.topMerchants,
        AskNoDataReason.noTransactions,
      );
    }
    return AskTopMerchantsAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      byCurrency: lists,
    );
  }

  // ------------------------------------------------------------ balance

  Future<AskAnswer> _balance(AskSlots s, AskEntities ents) async {
    final asked = _slotCurrency(s);
    final named = s.accountIds;
    final rows = [
      for (final a in await accounts())
        if (named.isEmpty
            ? a.account.kind.isAsset
            : named.contains(a.account.id))
          a,
    ];
    // Named accounts are reported one by one (a debit and a credit balance
    // are never added); with no name only asset accounts are summed.
    final perAccount = named.isNotEmpty;
    final sums = <String, Money>{};
    final asOf = <String, DateTime>{};
    final owner = <String, Account>{};
    for (final a in rows) {
      for (final b in a.balances) {
        final m = b.balance;
        if (m == null) continue;
        if (asked != null && m.currency != asked) continue;
        final k = perAccount
            ? '${a.account.id}|${m.currency.code}'
            : m.currency.code;
        sums[k] = sums[k] == null ? m : sums[k]! + m;
        owner[k] = a.account;
        final prev = asOf[k];
        if (prev == null || b.asOf.isAfter(prev)) asOf[k] = b.asOf;
      }
    }
    if (sums.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.accountBalance,
        AskNoDataReason.noAccounts,
      );
    }
    final codes = sums.keys.toList()..sort();
    return AskBalanceAnswer(
      figures: [
        for (final c in codes)
          AskBalanceFigure(
            sums[c]!,
            asOf[c]!,
            accountLabel: perAccount && rows.length > 1
                ? owner[c]!.label
                : null,
            liability: perAccount && !owner[c]!.kind.isAsset,
          ),
      ],
      liability: rows.isNotEmpty && rows.every((a) => !a.account.kind.isAsset),
      accountLabel: rows.length == 1 && named.isNotEmpty
          ? rows.single.account.label
          : null,
    );
  }

  // ------------------------------------------------------------- budget

  Future<AskAnswer> _budget(AskSlots s, ChartPeriod cycle) async {
    final asked = _slotCurrency(s);
    final budgets = await cycleBudgets();
    final codes = [
      for (final c in budgets.keys)
        if (asked == null || c == asked) c,
    ]..sort((x, y) => x.code.compareTo(y.code));
    if (codes.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.budgetRemaining,
        AskNoDataReason.noBudget,
      );
    }
    final figures = <AskBudgetFigure>[];
    for (final c in codes) {
      final r = await charts.categoryDonut(cycle, ChartFilter(currency: c));
      final spent = r is ChartReady<CategoryDonut> ? r.data.total : Money(c, 0);
      final budget = budgets[c]!;
      figures.add(
        AskBudgetFigure(
          budget: budget,
          spent: spent,
          remaining: budget - spent,
        ),
      );
    }
    return AskBudgetAnswer(cycle: cycle, figures: figures);
  }

  // --------------------------------------------------------------- dues

  Future<AskAnswer> _dues(AskSlots s, CivilDate now) async {
    final end = now.plusDays(askDuesWindowDays);
    final year = ChartPeriod(now.plusDays(-365), now);
    final asked = _slotCurrency(s);
    final currencies =
        asked != null
              ? [asked]
              : {
                  ...await charts.currenciesWithActivity(year),
                  Currency.of('EGP'),
                }.toList()
          ..sort((x, y) => x.code.compareTo(y.code));
    final figures = <AskDuesFigure>[];
    for (final c in currencies) {
      final r = await charts.installmentTimeline(now, _filter(c, s), months: 3);
      if (r is! ChartReady<List<InstallmentMonth>>) continue;
      final dues =
          <InstallmentDue>[
            for (final m in r.data)
              for (final d in m.dues)
                if (d.overdue || d.date <= end) d,
          ]..sort((x, y) {
            final c = x.date.epochDay.compareTo(y.date.epochDay);
            return c != 0 ? c : x.itemId.compareTo(y.itemId);
          });
      if (dues.isEmpty) continue;
      figures.add(
        AskDuesFigure(
          total: dues.fold<Money>(Money(c, 0), (a, d) => a + d.amount),
          dues: dues,
        ),
      );
    }
    if (figures.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.upcomingDues,
        AskNoDataReason.noDues,
      );
    }
    return AskDuesAnswer(windowEnd: end, figures: figures);
  }

  // ------------------------------------------------------------ biggest

  Future<AskAnswer> _biggest(
    AskSlots s,
    ChartPeriod p,
    AskEntities ents,
  ) async {
    final out = <BiggestExpense>[];
    for (final c in await _currencies(p, s)) {
      final b = await charts.biggestExpense(
        p,
        _filter(c, s),
        categoryId: s.categoryId,
        merchantNorms: s.merchantIds,
      );
      if (b != null) out.add(b);
    }
    if (out.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.biggestExpense,
        AskNoDataReason.noTransactions,
      );
    }
    return AskBiggestAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      figures: out,
    );
  }

  // ------------------------------------------------------------ savings

  Future<AskAnswer> _savings(AskSlots s, ChartPeriod p) async {
    final figures = <AskSavingsFigure>[];
    var sawSpendOnly = false;
    for (final c in await _currencies(p, s)) {
      final r = await charts.cashFlow([p], _filter(c, s));
      if (r is! ChartReady<List<CashFlowPoint>>) continue;
      final pt = r.data.single;
      if (pt.income.isZero &&
          pt.exchangedInOrZero.isZero &&
          pt.exchangedOutOrZero.isZero) {
        sawSpendOnly = true;
        continue;
      }
      figures.add(
        AskSavingsFigure(
          income: pt.income,
          spend: pt.spend,
          isPartial: pt.isPartial,
          exchangedIn: pt.exchangedIn,
          exchangedOut: pt.exchangedOut,
        ),
      );
    }
    if (figures.isEmpty) {
      return AskNoDataAnswer(
        AskIntent.savings,
        sawSpendOnly
            ? AskNoDataReason.noIncome
            : AskNoDataReason.noTransactions,
      );
    }
    return AskSavingsAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      figures: figures,
    );
  }

  // ----------------------------------------------------------- exchange

  /// One figure per currency pair, in both currencies; never summed across
  /// pairs. The bank rate comes from the legs.
  Future<AskAnswer> _exchange(AskSlots s, ChartPeriod p) async {
    final pairs = await charts.exchangePairs(p, accountIds: s.accountIds);
    final given = <String, Money>{};
    final received = <String, Money>{};
    for (final x in pairs) {
      final k = '${x.given.currency.code}>${x.received.currency.code}';
      given[k] = (given[k] ?? Money.zero(x.given.currency)) + x.given;
      received[k] =
          (received[k] ?? Money.zero(x.received.currency)) + x.received;
    }
    if (given.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.exchange,
        AskNoDataReason.noTransactions,
      );
    }
    final keys = given.keys.toList()..sort();
    return AskExchangeAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      figures: [
        for (final k in keys)
          AskExchangeFigure(given: given[k]!, received: received[k]!),
      ],
    );
  }

  // ------------------------------------------- plan ahead (T-398)

  AskNoDataAnswer _off(AskIntent i) =>
      AskNoDataAnswer(i, AskNoDataReason.unavailable);

  Future<AskAnswer> _goalLeft(AskSlots s) async {
    final src = goals;
    if (src == null || !goalsEnabled()) return _off(AskIntent.goalLeft);
    final all = await src();
    if (all.isEmpty) {
      return const AskNoDataAnswer(AskIntent.goalLeft, AskNoDataReason.noGoals);
    }
    if (s.goalIds.isEmpty && s.goalNameUnmatched) {
      return const AskNoDataAnswer(
        AskIntent.goalLeft,
        AskNoDataReason.goalNotFound,
      );
    }
    final chosen = s.goalIds.isEmpty
        ? all
        : [
            for (final g in all)
              if (s.goalIds.contains(g.id)) g,
          ];
    if (chosen.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.goalLeft,
        AskNoDataReason.goalNotFound,
      );
    }
    return AskGoalLeftAnswer(chosen.take(askMaxGoalLines).toList());
  }

  Future<AskAnswer> _fees(AskSlots s, ChartPeriod p) async {
    final src = fees;
    if (src == null) return _off(AskIntent.feesPaid);
    final figures = [
      for (final f in await src(p, _slotCurrency(s)))
        if (f.count > 0 && f.total.isPositive) f,
    ]..sort((a, b) => a.total.currency.code.compareTo(b.total.currency.code));
    if (figures.isEmpty) {
      return const AskNoDataAnswer(AskIntent.feesPaid, AskNoDataReason.noFees);
    }
    return AskFeesAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      figures: figures,
    );
  }

  /// One tightest day per currency. A currency with no forecast is left out;
  /// when none has one, the calmest matching reason is the answer.
  Future<AskAnswer> _tightest(AskSlots s, CivilDate now) async {
    final src = forecast;
    if (src == null || !forecastEnabled()) return _off(AskIntent.tightestDay);
    final asked = _slotCurrency(s);
    final currencies =
        asked != null
              ? [asked]
              : {
                  ...await charts.currenciesWithActivity(
                    ChartPeriod(now.plusDays(-365), now),
                  ),
                  Currency.of('EGP'),
                }.toList()
          ..sort((x, y) => x.code.compareTo(y.code));
    final figures = <AskTightestFigure>[];
    var nothingComing = false;
    var disabled = false;
    for (final c in currencies) {
      final o = await src(c);
      switch (o) {
        case ForecastReady(:final view):
          figures.add(
            AskTightestFigure(
              date: view.result.tightest.date,
              left: view.result.tightest.left,
            ),
          );
        case ForecastEmpty(:final reason):
          switch (reason) {
            case ForecastEmptyReason.nothingComing:
              nothingComing = true;
            case ForecastEmptyReason.disabled:
              disabled = true;
            case ForecastEmptyReason.noStart:
              break;
          }
      }
    }
    if (figures.isNotEmpty) return AskTightestDayAnswer(figures);
    if (disabled && !nothingComing) return _off(AskIntent.tightestDay);
    return AskNoDataAnswer(
      AskIntent.tightestDay,
      nothingComing
          ? AskNoDataReason.forecastNothingComing
          : AskNoDataReason.forecastNoStart,
    );
  }

  // -------------------------------------------------------------- roast

  /// A roast uses ONE currency (the one with the most spend, or the one
  /// asked for): a joke about a figure never mixes currencies.
  Future<AskAnswer> _roast(
    AskSlots s,
    ChartPeriod p,
    int seed,
    Set<RoastKind> recent,
  ) async {
    Currency? best;
    CategoryDonut? bestDonut;
    for (final c in await _currencies(p, s)) {
      final r = await charts.categoryDonut(p, ChartFilter(currency: c));
      if (r is! ChartReady<CategoryDonut>) continue;
      if (bestDonut == null || r.data.total.minor > bestDonut.total.minor) {
        best = c;
        bestDonut = r.data;
      }
    }
    if (best == null || bestDonut == null) {
      return const AskNoDataAnswer(
        AskIntent.roast,
        AskNoDataReason.noTransactions,
      );
    }
    final f = ChartFilter(currency: best);
    final facts = <RoastFact>[];

    final top = bestDonut.slices.first;
    if (top.categoryId != null && top.shareBp >= roastTopCategoryShareBp) {
      facts.add(
        RoastFact(
          RoastKind.topCategory,
          amount: top.amount,
          shareBp: top.shareBp,
          categoryId: top.categoryId,
        ),
      );
    }
    final merchants = await charts.topMerchants(p, f, limit: 1);
    if (merchants is ChartReady<List<MerchantSpend>>) {
      final m = merchants.data.first;
      if (m.count >= roastMerchantMinVisits) {
        facts.add(
          RoastFact(
            RoastKind.merchantRegular,
            amount: m.amount,
            count: m.count,
            name: m.name,
          ),
        );
      }
    }
    final pattern = await charts.dayHourPattern(p, f);
    if (pattern is ChartReady<DayHourPattern>) {
      final all = pattern.data.byHour.values.fold<int>(
        0,
        (a, c) => a + c.count,
      );
      final late = [
        for (var h = 0; h < roastLateNightEndHour; h++) pattern.data.byHour[h]!,
      ].fold<int>(0, (a, c) => a + c.count);
      if (all > 0 && late * 10000 ~/ all >= roastLateNightShareBp) {
        facts.add(RoastFact(RoastKind.lateNight, count: late));
      }
      final days = pattern.data.byWeekday;
      final total = days.values.fold<int>(0, (a, c) => a + c.spend.minor);
      // Friday and Saturday are the Egyptian weekend.
      final weekend = days[5]!.spend.minor + days[6]!.spend.minor;
      if (total > 0 && weekend * 10000 ~/ total >= roastWeekendShareBp) {
        facts.add(
          RoastFact(
            RoastKind.weekendHeavy,
            amount: Money(best, weekend),
            shareBp: weekend * 10000 ~/ total,
          ),
        );
      }
    }
    final big = await charts.biggestExpense(p, f);
    if (big != null) {
      facts.add(
        RoastFact(
          RoastKind.biggestExpense,
          amount: big.amount,
          name: big.merchant,
        ),
      );
    }
    final subs = await charts.subscriptionsAnnual(f);
    if (subs is ChartReady<SubscriptionsAnnual> &&
        subs.data.items.length >= roastSubscriptionsMin) {
      facts.add(
        RoastFact(
          RoastKind.subscriptions,
          amount: subs.data.annualTotal,
          count: subs.data.items.length,
        ),
      );
    }
    facts.add(RoastFact(RoastKind.calm, amount: bestDonut.total));
    return AskRoastAnswer(
      period: p,
      fact: pickRoastFact(facts, seed, recent: recent),
    );
  }
}

/// Roast thresholds (basis points unless noted).
const int roastTopCategoryShareBp = 3000;
const int roastMerchantMinVisits = 4;
const int roastLateNightEndHour = 5;
const int roastLateNightShareBp = 1000;
const int roastWeekendShareBp = 4500;
const int roastSubscriptionsMin = 3;
