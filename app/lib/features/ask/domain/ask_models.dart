// T-110: the answers of Ask Zaghlol (FR-CHAT-01/03/04/05). Pure Dart.
// Every figure is a `Money` in ONE currency, and an answer holds one figure
// per currency; nothing is ever converted or summed across currencies
// (CLAUDE.md §2.4). An answer is data, never text: the screen (T-111) turns
// it into Egyptian Arabic or English from ARB keys. Nothing here logs, and
// `toString` of every answer is redacted.

import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../forecast/domain/forecast_view.dart' show ForecastStartSource;
import '../../insights/domain/chart_models.dart';

/// What a spend answer is about.
enum AskTarget { everything, category, merchant, card }

sealed class AskAnswer {
  const AskAnswer();

  @override
  String toString() => '$runtimeType(<redacted>)';
}

/// "How much did I spend ...": one figure per currency.
final class AskSpendAnswer extends AskAnswer {
  const AskSpendAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.target,
    required this.figures,
    this.categoryId,
    this.targetLabel,
  });

  final ChartPeriod period;
  final bool periodDefaulted;
  final AskTarget target;

  /// The category id (localized by the screen) when [target] is category.
  final String? categoryId;

  /// The merchant or card name as the user has it, when [target] is
  /// merchant or card.
  final String? targetLabel;

  /// Net spend per currency, sorted by currency code; never empty and never
  /// two of the same currency.
  final List<Money> figures;
}

final class AskCompareFigure {
  const AskCompareFigure({
    required this.current,
    required this.previous,
    required this.deltaBp,
  });
  final Money current;
  final Money previous;

  /// (current - previous) / previous in basis points; null when previous is 0.
  final int? deltaBp;
}

final class AskCompareAnswer extends AskAnswer {
  const AskCompareAnswer({
    required this.current,
    required this.previous,
    required this.figures,
    required this.target,
    this.categoryId,
    this.targetLabel,
  });
  final ChartPeriod current;
  final ChartPeriod previous;
  final AskTarget target;
  final String? categoryId;
  final String? targetLabel;
  final List<AskCompareFigure> figures;
}

final class AskTopMerchantsAnswer extends AskAnswer {
  const AskTopMerchantsAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.byCurrency,
  });
  final ChartPeriod period;
  final bool periodDefaulted;

  /// Per currency (sorted by code), the top merchants, biggest first.
  final List<List<MerchantSpend>> byCurrency;
}

final class AskBalanceFigure {
  const AskBalanceFigure(
    this.amount,
    this.asOf, {
    this.accountLabel,
    this.liability = false,
  });
  final Money amount;

  /// Set when the figure is one named account's own balance.
  final String? accountLabel;

  /// The figure is a card or BNPL balance, not money the user holds.
  final bool liability;

  /// UTC time of the newest message the figure comes from.
  final DateTime asOf;
}

final class AskBalanceAnswer extends AskAnswer {
  const AskBalanceAnswer({
    required this.figures,
    required this.liability,
    this.accountLabel,
  });

  /// Per currency, sorted by code.
  final List<AskBalanceFigure> figures;

  /// Set when exactly one account was named.
  final String? accountLabel;

  /// Every account counted is a card or BNPL balance (a debt or a limit),
  /// so the figure is not money the user holds.
  final bool liability;
}

final class AskBudgetFigure {
  const AskBudgetFigure({
    required this.budget,
    required this.spent,
    required this.remaining,
  });
  final Money budget;
  final Money spent;

  /// `budget - spent`; negative when over budget.
  final Money remaining;
  bool get isOver => remaining.isNegative;
}

final class AskBudgetAnswer extends AskAnswer {
  const AskBudgetAnswer({
    required this.cycle,
    required this.figures,
    this.categoryId,
  });
  final ChartPeriod cycle;
  final List<AskBudgetFigure> figures;

  /// T-429: set when the figures are one category's budget; null: overall.
  final String? categoryId;
}

final class AskDuesFigure {
  const AskDuesFigure({required this.total, required this.dues});
  final Money total;
  final List<InstallmentDue> dues;
}

final class AskDuesAnswer extends AskAnswer {
  const AskDuesAnswer({required this.windowEnd, required this.figures});

  /// Dues up to this date (inclusive) and anything overdue.
  final CivilDate windowEnd;
  final List<AskDuesFigure> figures;
}

final class AskBiggestAnswer extends AskAnswer {
  const AskBiggestAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.figures,
  });
  final ChartPeriod period;
  final bool periodDefaulted;

  /// One expense per currency, sorted by currency code.
  final List<BiggestExpense> figures;
}

final class AskSavingsFigure {
  const AskSavingsFigure({
    required this.income,
    required this.spend,
    required this.isPartial,
    this.exchangedIn,
    this.exchangedOut,
  });
  final Money income;
  final Money spend;
  final bool isPartial;

  /// T-282: exchanged money (own series, never income or spend). Null reads
  /// as zero.
  final Money? exchangedIn;
  final Money? exchangedOut;

  /// Same rule as Home "left": income + exchanged in - spend - exchanged
  /// out. Negative when the user spent more than they had.
  Money get net =>
      income +
      (exchangedIn ?? Money.zero(income.currency)) -
      spend -
      (exchangedOut ?? Money.zero(income.currency));
}

/// One currency pair exchanged in a period: [given] (out leg total) for
/// [received] (in leg total). The bank rate is what the bank actually
/// applied, read from the two legs, never a market rate.
final class AskExchangeFigure {
  const AskExchangeFigure({required this.given, required this.received});
  final Money given;
  final Money received;

  /// The pair's rate times 1000 and the currency it is quoted in: the
  /// currency with the bigger major amount, per one unit of the other
  /// (so "1 USD = 48.5 EGP"). Null when either side is zero.
  ({int milli, Currency perUnitOf, Currency quotedIn})? get rate {
    if (given.minor <= 0 || received.minor <= 0) return null;
    final g = given.minor * _pow10(received.currency.exponent);
    final r = received.minor * _pow10(given.currency.exponent);
    // g/r = given major per received major.
    if (g >= r) {
      return (
        milli: (g * 1000 + r ~/ 2) ~/ r,
        perUnitOf: received.currency,
        quotedIn: given.currency,
      );
    }
    return (
      milli: (r * 1000 + g ~/ 2) ~/ g,
      perUnitOf: given.currency,
      quotedIn: received.currency,
    );
  }

  static int _pow10(int e) {
    var v = 1;
    for (var i = 0; i < e; i++) {
      v *= 10;
    }
    return v;
  }
}

/// "How much did I exchange": one figure per currency pair (never summed
/// across pairs or currencies).
final class AskExchangeAnswer extends AskAnswer {
  const AskExchangeAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.figures,
  });
  final ChartPeriod period;
  final bool periodDefaulted;
  final List<AskExchangeFigure> figures;
}

final class AskSavingsAnswer extends AskAnswer {
  const AskSavingsAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.figures,
  });
  final ChartPeriod period;
  final bool periodDefaulted;
  final List<AskSavingsFigure> figures;
}

/// Roast fact kinds (FR-CHAT-04). Each maps to a set of ARB templates that
/// joke about the spending only (A-18): never the person, religion, body
/// or family.
enum RoastKind {
  topCategory,
  merchantRegular,
  lateNight,
  weekendHeavy,
  biggestExpense,
  subscriptions,
  calm,
}

final class RoastFact {
  const RoastFact(
    this.kind, {
    this.amount,
    this.count,
    this.shareBp,
    this.categoryId,
    this.name,
  });
  final RoastKind kind;
  final Money? amount;
  final int? count;
  final int? shareBp;
  final String? categoryId;

  /// A merchant name as the user has it.
  final String? name;

  @override
  String toString() => 'RoastFact($kind)';
}

final class AskRoastAnswer extends AskAnswer {
  const AskRoastAnswer({required this.period, required this.fact});
  final ChartPeriod period;
  final RoastFact fact;
}

enum AskNoDataReason {
  /// Nothing matching in the period.
  noTransactions,
  noBudget,
  noAccounts,
  noDues,
  noIncome,

  /// T-398: the user has no goal / no fee in the period.
  noGoals,
  noFees,

  /// T-398: the user named a goal they do not have.
  goalNotFound,

  /// T-398: the forecast has no starting balance or budget in the currency.
  forecastNoStart,

  /// T-398: a start exists but nothing is due, expected or spent ahead.
  forecastNothingComing,

  /// T-398: the feature is switched off (a local gate); the question gets
  /// the normal "can't answer that yet" reply, on the phone.
  unavailable,
}

/// T-398: one goal's progress. [saved] and [target] are minor units of
/// [currency], or milligrams when [gold]. Goal names are the user's own text
/// and live only in this on-phone answer.
final class AskGoalFigure {
  const AskGoalFigure({
    required this.id,
    required this.name,
    required this.saved,
    required this.gold,
    this.currency,
    this.target,
    this.counted = true,
  });
  final String id;
  final String name;
  final int saved;

  /// False when the linked account is hidden: no figure is given.
  final bool counted;
  final int? target;
  final bool gold;

  /// Null for a gold goal (grams).
  final Currency? currency;

  /// 0 or more; null without a target.
  int? get left =>
      target == null ? null : (target! > saved ? target! - saved : 0);
  bool get reached => target != null && saved >= target!;

  /// 0..100, rounded down.
  int get percent {
    final t = target;
    if (t == null || t <= 0) return 0;
    final p = saved * 100 ~/ t;
    return p > 100 ? 100 : p;
  }
}

/// T-398 (FR-CHAT-06): what is left for the asked goal, or for each goal.
/// One line per goal; goals are never added up.
final class AskGoalLeftAnswer extends AskAnswer {
  const AskGoalLeftAnswer(this.goals);
  final List<AskGoalFigure> goals;
}

final class AskFeesFigure {
  const AskFeesFigure({required this.total, required this.count});
  final Money total;
  final int count;
}

/// T-398: the fees paid in a period, one figure per currency.
final class AskFeesAnswer extends AskAnswer {
  const AskFeesAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.figures,
  });
  final ChartPeriod period;
  final bool periodDefaulted;
  final List<AskFeesFigure> figures;
}

final class AskTightestFigure {
  const AskTightestFigure({required this.date, required this.left});
  final CivilDate date;

  /// The estimated money left at the end of [date]; may be negative.
  final Money left;
}

/// T-398: the tightest day of the forecast, one per currency; always an
/// estimate ("≈").
final class AskTightestDayAnswer extends AskAnswer {
  const AskTightestDayAnswer(this.figures);
  final List<AskTightestFigure> figures;
}

/// T-415: one currency's pace of the current budget month.
final class AskPaceDriver {
  const AskPaceDriver({required this.categoryId, required this.delta});

  /// Null: the uncategorised rows.
  final String? categoryId;

  /// How much more than the same days of the cycle before (positive).
  final Money delta;
}

final class AskPaceFigure {
  const AskPaceFigure({
    required this.state,
    required this.bp,
    required this.day,
    required this.spent,
    required this.compared,
    required this.comparedRange,
    required this.drivers,
    this.ideal,
  });

  /// The one pace verdict: the answer and the chip label both read it.
  final PaceState state;

  /// Percentage change against the base in basis points; null when the base
  /// is zero.
  final int? bp;

  /// Elapsed days of the cycle (1-based day of today).
  final int day;
  final Money spent;

  /// The budget's even pace for [day] days; null without a budget.
  final Money? ideal;

  /// What the cycle before had spent by the same day.
  final Money compared;

  /// The same days of the cycle before (for example 25 Oct - 5 Nov).
  final ChartPeriod comparedRange;

  /// Up to two, only when [state] is faster.
  final List<AskPaceDriver> drivers;
  bool get hasBudget => ideal != null;
}

/// T-415 (FR-CHAT-08): always about the current budget month.
final class AskPaceAnswer extends AskAnswer {
  const AskPaceAnswer({required this.cycle, required this.figures});
  final ChartPeriod cycle;
  final List<AskPaceFigure> figures;
}

final class AskMonthEndFigure {
  const AskMonthEndFigure({
    required this.date,
    required this.left,
    required this.startSource,
    required this.asOf,
  });

  /// The forecast's last day (the day before the next payday).
  final CivilDate date;

  /// Estimated money left at the end of [date]; may be negative.
  final Money left;
  final ForecastStartSource startSource;

  /// The day the starting point was read.
  final CivilDate asOf;
}

/// T-415 (FR-CHAT-09): the forecast's month-end estimate, always "≈".
final class AskMonthEndAnswer extends AskAnswer {
  const AskMonthEndAnswer(this.figures);
  final List<AskMonthEndFigure> figures;
}

final class AskTopDayFigure {
  const AskTopDayFigure({
    required this.day,
    required this.amount,
    required this.categoryId,
  });
  final CivilDate day;
  final Money amount;

  /// Null: the day's biggest share is uncategorised.
  final String? categoryId;
}

/// T-415 (FR-CHAT-10): the day with the most net spend, per currency.
final class AskTopSpendDayAnswer extends AskAnswer {
  const AskTopSpendDayAnswer({
    required this.period,
    required this.periodDefaulted,
    required this.figures,
  });
  final ChartPeriod period;
  final bool periodDefaulted;
  final List<AskTopDayFigure> figures;
}

/// The question was understood and there is nothing to report.
final class AskNoDataAnswer extends AskAnswer {
  const AskNoDataAnswer(this.intent, this.reason);
  final AskIntent intent;
  final AskNoDataReason reason;
}

/// The question was not understood. Never a number (FR-CHAT-03); the chips
/// are the example questions.
final class AskFallbackAnswer extends AskAnswer {
  const AskFallbackAnswer(this.reason, this.chips);
  final AskUnrecognizedReason reason;
  final List<AskChip> chips;
}

/// Reading the data failed (database error). Carries no detail.
final class AskUnavailableAnswer extends AskAnswer {
  const AskUnavailableAnswer();
}

/// The chips offered when a question is not understood (FR-CHAT-05).
const List<AskChip> askFallbackChips = [
  AskChip.spendThisMonth,
  AskChip.topMerchants,
  AskChip.budgetLeft,
  AskChip.biggestExpense,
  AskChip.balance,
  AskChip.roast,
];

/// The chips offered under an answer of [intent]: its natural follow-ups.
List<AskChip> followUpChips(AskIntent intent) => switch (intent) {
  AskIntent.spend => const [
    AskChip.compareMonths,
    AskChip.topMerchants,
    AskChip.biggestExpense,
  ],
  AskIntent.comparePeriods => const [
    AskChip.spendThisMonth,
    AskChip.topMerchants,
  ],
  AskIntent.topMerchants => const [
    AskChip.biggestExpense,
    AskChip.spendThisMonth,
  ],
  AskIntent.accountBalance => const [AskChip.budgetLeft, AskChip.upcomingDues],
  AskIntent.budgetRemaining => const [
    AskChip.spendThisMonth,
    AskChip.upcomingDues,
  ],
  AskIntent.upcomingDues => const [AskChip.budgetLeft, AskChip.balance],
  AskIntent.biggestExpense => const [AskChip.topMerchants, AskChip.roast],
  AskIntent.savings => const [AskChip.spendThisMonth, AskChip.compareMonths],
  AskIntent.roast => const [AskChip.savings, AskChip.topMerchants],
  AskIntent.exchange => const [AskChip.spendThisMonth, AskChip.savings],
  AskIntent.goalLeft => const [AskChip.budgetLeft, AskChip.savings],
  AskIntent.feesPaid => const [AskChip.spendThisMonth, AskChip.topMerchants],
  AskIntent.tightestDay => const [AskChip.upcomingDues, AskChip.budgetLeft],
  AskIntent.paceDrivers ||
  AskIntent.monthEndLeft ||
  AskIntent.topSpendDay => const [AskChip.spendThisMonth, AskChip.budgetLeft],
};
