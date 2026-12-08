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
import '../domain/chart_ask_binding.dart';
import '../domain/roast_picker.dart';

/// Reads what the answers need besides the chart queries.
typedef AccountsSource = Future<List<AccountWithBalances>> Function();
typedef BudgetsSource = Future<Map<Currency, Money>> Function();

/// T-429: the budget figures (one per currency) of a category's budget in a
/// cycle, rollover included; empty when the category has no budget.
typedef CategoryBudgetsSource = Future<List<AskBudgetFigure>> Function(
  String categoryId,
  Cycle cycle,
);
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
    this.categoryBudgets,
    this.goalsEnabled = _on,
    this.forecastEnabled = _on,
    this.primaryCurrency,
  });

  /// BR-CHT-13: the user's primary currency, listed first by the T-415
  /// answers. Null: by code.
  final Currency? Function()? primaryCurrency;

  static bool _on() => true;

  /// T-398. A null source reads as "not available" (the normal "can't
  /// answer that yet" reply, never the online helper).
  final GoalsSource? goals;
  final FeesSource? fees;
  final ForecastSource? forecast;

  /// T-429: a category's budget left. Null: every category reads as having
  /// no budget (its spend is answered instead).
  final CategoryBudgetsSource? categoryBudgets;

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

  /// T-415: answers a chart chip. The periods are given (already resolved by
  /// the chart), so no text is parsed and nothing can reach the online
  /// helper: this method has no path to [AskFallbackAnswer]. Never throws.
  Future<AskAnswer> askResolved(ChartAskBinding b) async {
    try {
      final sched = await schedule();
      final now = today();
      final first = await charts.firstDataDay();
      final period =
          b.period ??
          resolveAskPeriod(
            const AskPeriod(AskPeriodKind.month),
            now,
            sched,
            firstDay: first,
          );
      final compare = b.compareWith ?? _before(period, sched);
      return await _dispatch(
        b.intent,
        AskSlots(currencyCode: b.currencyCode, categoryId: b.categoryId),
        period,
        compare,
        AskEntities.none,
        0,
        const {},
        now,
      );
    } on Object {
      return const AskUnavailableAnswer();
    }
  }

  /// The period just before [p]: the cycle before when [p] is a cycle, else
  /// the same number of days ending the day before.
  ChartPeriod _before(ChartPeriod p, PaydaySchedule sched) {
    final c = sched.cycleOn(p.from);
    if (ChartPeriod.cycle(c) == p) return ChartPeriod.cycle(sched.before(c));
    return ChartPeriod(p.from.plusDays(-p.lengthDays), p.from.plusDays(-1));
  }

  // ------------------------------------------------------------ routing

  /// Resolution: the slots' periods become [ChartPeriod]s on the phone's
  /// clock and schedule. Everything after that is [_dispatch].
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
    // A day-kind period parsed from the cue word of "top spend day" ("which
    // day...") is not a period the user asked for: default month.
    final asked = s.period;
    final dropped =
        intent == AskIntent.topSpendDay && asked?.kind == AskPeriodKind.day;
    final slots = dropped
        ? AskSlots(
            period: const AskPeriod(AskPeriodKind.month),
            periodDefaulted: true,
            currencyCode: s.currencyCode,
            accountIds: s.accountIds,
            merchantIds: s.merchantIds,
            categoryId: s.categoryId,
          )
        : s;
    return _dispatch(
      intent,
      slots,
      res(slots.period ?? const AskPeriod(AskPeriodKind.month)),
      res(
        slots.compareWith ?? const AskPeriod(AskPeriodKind.month, offset: -1),
      ),
      ents,
      seed,
      recent,
      now,
    );
  }

  /// One intent logic for text, chips and chart bindings.
  Future<AskAnswer> _dispatch(
    AskIntent intent,
    AskSlots s,
    ChartPeriod period,
    ChartPeriod compareWith,
    AskEntities ents,
    int seed,
    Set<RoastKind> recent,
    CivilDate now,
  ) async {
    return switch (intent) {
      AskIntent.spend => _spend(s, period, ents),
      AskIntent.comparePeriods => _compare(s, period, compareWith, ents),
      AskIntent.topMerchants => _top(s, period),
      AskIntent.accountBalance => _balance(s, ents),
      AskIntent.budgetRemaining => _budget(s, period, ents),
      AskIntent.upcomingDues => _dues(s, now),
      AskIntent.biggestExpense => _biggest(s, period, ents),
      AskIntent.savings => _savings(s, period),
      AskIntent.exchange => _exchange(s, period),
      AskIntent.roast => _roast(s, period, seed, recent),
      AskIntent.goalLeft => _goalLeft(s),
      AskIntent.feesPaid => _fees(s, period),
      AskIntent.tightestDay => _tightest(s, now),
      // T-415: all three answer on the phone, whatever the data or gates
      // say; none returns AskFallbackAnswer (the only type LlmAskFlow sends
      // online).
      AskIntent.paceDrivers => _pace(s),
      AskIntent.monthEndLeft => _monthEnd(s, now),
      AskIntent.topSpendDay => _topDay(s, period),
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

  Future<AskAnswer> _budget(
    AskSlots s,
    ChartPeriod cycle,
    AskEntities ents,
  ) async {
    // T-429 (FU-545): "what is left for travel / food / Carrefour". A
    // category with a budget answers its budget left; a category without
    // one, or a place, answers what was spent there this month. Always on
    // the phone, never online.
    if (s.merchantIds.isNotEmpty) return _spend(s, cycle, ents);
    final catId = s.categoryId;
    if (catId != null) {
      final src = categoryBudgets;
      final asked = _slotCurrency(s);
      final figs = src == null
          ? const <AskBudgetFigure>[]
          : [
              for (final f in await src(
                catId,
                (await schedule()).cycleOn(cycle.from),
              ))
                if (asked == null || f.budget.currency == asked) f,
            ];
      if (figs.isEmpty) return _spend(s, cycle, ents);
      figs.sort(
        (x, y) => x.budget.currency.code.compareTo(y.budget.currency.code),
      );
      return AskBudgetAnswer(cycle: cycle, figures: figs, categoryId: catId);
    }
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

  /// The forecasts of every currency Ask can ask about (the one named, else
  /// those with activity in the last year, plus EGP), in code order.
  Future<({List<ForecastView> views, bool nothingComing, bool disabled})>
  _forecasts(AskSlots s, CivilDate now, ForecastSource src) async {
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
    final views = <ForecastView>[];
    var nothingComing = false;
    var disabled = false;
    for (final c in currencies) {
      final o = await src(c);
      switch (o) {
        case ForecastReady(:final view):
          views.add(view);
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
    return (views: views, nothingComing: nothingComing, disabled: disabled);
  }

  /// One tightest day per currency. A currency with no forecast is left out;
  /// when none has one, the calmest matching reason is the answer.
  Future<AskAnswer> _tightest(AskSlots s, CivilDate now) async {
    final src = forecast;
    if (src == null || !forecastEnabled()) return _off(AskIntent.tightestDay);
    final r = await _forecasts(s, now, src);
    if (r.views.isNotEmpty) {
      return AskTightestDayAnswer([
        for (final v in r.views)
          AskTightestFigure(
            date: v.result.tightest.date,
            left: v.result.tightest.left,
          ),
      ]);
    }
    if (r.disabled && !r.nothingComing) return _off(AskIntent.tightestDay);
    return AskNoDataAnswer(
      AskIntent.tightestDay,
      r.nothingComing
          ? AskNoDataReason.forecastNothingComing
          : AskNoDataReason.forecastNoStart,
    );
  }

  // ------------------------------------- charts plus: the three (T-415)

  /// BR-CHT-13: the primary currency first, the rest by code.
  List<T> _primaryFirst<T>(List<T> items, Currency Function(T) of) {
    final primary = primaryCurrency?.call();
    final out = [...items]
      ..sort((a, b) {
        final x = of(a), y = of(b);
        if (primary != null && x != y) {
          if (x == primary) return -1;
          if (y == primary) return 1;
        }
        return x.code.compareTo(y.code);
      });
    return out;
  }

  /// The pace of the current budget month in [c]: the one function behind the
  /// answer and the chip label (T-417 reads it through `askPaceProvider`).
  /// Null when nothing was spent so far in [c]. Never reads outside the
  /// counted spend SQL, so a hidden account's rows never count.
  Future<AskPaceFigure?> paceFor(Currency c, {Set<String>? accountIds}) async {
    final sched = await schedule();
    final now = today();
    final cycle = sched.cycleOn(now);
    final f = ChartFilter(currency: c, accountIds: accountIds ?? const {});
    final elapsed = now.difference(cycle.start) + 1;
    final cut = ChartPeriod(cycle.start, now);
    final prevCycle = sched.before(cycle);
    final prevDays = prevCycle.end.difference(prevCycle.start) + 1;
    final prevCut = ChartPeriod(
      prevCycle.start,
      prevCycle.start.plusDays((elapsed < prevDays ? elapsed : prevDays) - 1),
    );
    int sum(List<int> l) => l.fold<int>(0, (a, b) => a + b);
    final spent = sum(await charts.dailySpend(cut, f));
    if (spent <= 0) return null;
    final prevSpent = sum(await charts.dailySpend(prevCut, f));
    final budget = await charts.overallBudget(c);
    final budgetMinor = budget != null && budget.minor > 0
        ? budget.minor
        : null;
    final length = cycle.end.difference(cycle.start) + 1;
    final r = paceState(
      spent: spent,
      elapsed: elapsed,
      length: length,
      budget: budgetMinor,
      prevSpent: prevSpent,
    );
    final drivers = paceDrivers(
      state: r.state,
      now: await charts.categoryTotals(cut, f),
      prev: await charts.categoryTotals(prevCut, f),
      spent: spent,
    );
    return AskPaceFigure(
      state: r.state,
      bp: r.bp,
      day: elapsed,
      spent: Money(c, spent),
      ideal: budgetMinor == null
          ? null
          : Money(
              c,
              roundDiv(
                BigInt.from(budgetMinor) * BigInt.from(elapsed),
                BigInt.from(length),
                MoneyRounding.halfAwayFromZero,
              ).toInt(),
            ),
      compared: Money(c, prevSpent),
      comparedRange: prevCut,
      drivers: [
        for (final d in drivers)
          AskPaceDriver(
            categoryId: d.id.isEmpty ? null : d.id,
            delta: Money(c, d.delta),
          ),
      ],
    );
  }

  /// FR-CHAT-08: always the current budget month (BR-CHT-12); the period slot
  /// is ignored. One figure per currency, primary first.
  Future<AskAnswer> _pace(AskSlots s) async {
    final sched = await schedule();
    final cycle = sched.cycleOn(today());
    final figures = <AskPaceFigure>[];
    for (final c in await _currencies(ChartPeriod.cycle(cycle), s)) {
      final f = await paceFor(c, accountIds: s.accountIds);
      if (f != null) figures.add(f);
    }
    if (figures.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.paceDrivers,
        AskNoDataReason.noTransactions,
      );
    }
    return AskPaceAnswer(
      cycle: ChartPeriod.cycle(cycle),
      figures: _primaryFirst(figures, (f) => f.spent.currency),
    );
  }

  /// FR-CHAT-09: the forecast's estimate for its last day, per currency.
  Future<AskAnswer> _monthEnd(AskSlots s, CivilDate now) async {
    final src = forecast;
    if (src == null || !forecastEnabled()) {
      return _off(AskIntent.monthEndLeft);
    }
    final r = await _forecasts(s, now, src);
    if (r.views.isNotEmpty) {
      return AskMonthEndAnswer(
        _primaryFirst([
          for (final v in r.views)
            AskMonthEndFigure(
              date: v.lastDay,
              left: v.result.days.last.left,
              startSource: v.startSource,
              asOf: v.today,
            ),
        ], (f) => f.left.currency),
      );
    }
    if (r.disabled && !r.nothingComing) return _off(AskIntent.monthEndLeft);
    return AskNoDataAnswer(
      AskIntent.monthEndLeft,
      r.nothingComing
          ? AskNoDataReason.forecastNothingComing
          : AskNoDataReason.forecastNoStart,
    );
  }

  /// FR-CHAT-10: the day with the most net spend in [p] (same counting as the
  /// charts), its amount and its biggest category. Ties go to the later day.
  Future<AskAnswer> _topDay(AskSlots s, ChartPeriod p) async {
    final figures = <AskTopDayFigure>[];
    for (final c in await _currencies(p, s)) {
      final f = _filter(c, s);
      final daily = await charts.dailySpend(p, f);
      final day = topSpendDay([
        for (var i = 0; i < daily.length; i++)
          (day: p.from.plusDays(i), spent: daily[i]),
      ]);
      if (day == null) continue;
      final totals = await charts.categoryTotals(ChartPeriod(day, day), f);
      final cat = topCategoryOfDay(totals);
      figures.add(
        AskTopDayFigure(
          day: day,
          amount: Money(c, daily[day.difference(p.from)]),
          categoryId: cat == null || cat.isEmpty ? null : cat,
        ),
      );
    }
    if (figures.isEmpty) {
      return const AskNoDataAnswer(
        AskIntent.topSpendDay,
        AskNoDataReason.noTransactions,
      );
    }
    return AskTopSpendDayAnswer(
      period: p,
      periodDefaulted: s.periodDefaulted,
      figures: _primaryFirst(figures, (f) => f.amount.currency),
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
