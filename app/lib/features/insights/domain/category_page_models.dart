// T-414 (charts-plus §3): the read model of the category page (S-29). Pure
// data; integer minor units of one currency, basis points, no double.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'chart_models.dart';
import 'chart_period_selection.dart';

/// The family key of every S-29 provider: the page's currency, category
/// (null = uncategorised) and the chart period chosen at tap time (A-86).
final class CategoryPageKey {
  const CategoryPageKey(this.code, this.categoryId, this.selection);

  final String code;
  final String? categoryId;
  final ChartPeriodSelection selection;

  @override
  bool operator ==(Object other) =>
      other is CategoryPageKey &&
      other.code == code &&
      other.categoryId == categoryId &&
      other.selection == selection;

  @override
  int get hashCode => Object.hash(code, categoryId, selection);

  @override
  String toString() => 'CategoryPageKey($code)';
}

/// A category's names, archived rows included.
typedef CategoryNames = ({String ar, String en});

/// The three figures and the header (FR-CHT-15).
final class CategoryPageFigures {
  const CategoryPageFigures({
    required this.period,
    required this.exists,
    required this.amount,
    required this.count,
    required this.shareBp,
    required this.average,
    required this.leftOfBudget,
    required this.otherCurrencies,
    this.budgetInOtherCurrency = false,
  });

  final ChartPeriod period;

  /// T-430: the category has a budget, but only in another currency, so the
  /// page shows the count tile rather than "Set budget".
  final bool budgetInOtherCurrency;

  /// False when the category has no slice in the period (EC-89): the page
  /// shows its Empty state.
  final bool exists;

  /// Net spend of the slice (zero when [exists] is false).
  final Money amount;
  final int count;
  final int shareBp;

  /// `meanMinor(amount, count)`; null when [count] is 0.
  final Money? average;

  /// Budget remaining (rollover included, may be negative); null unless the
  /// period is one cycle and the category has a budget in this currency.
  /// When null the tile shows [count] instead (EC-95).
  final Money? leftOfBudget;

  /// The same category's slice in each other currency with activity, > 0.
  final List<Money> otherCurrencies;
}

/// One bar of the six periods.
final class CategoryPageBar {
  const CategoryPageBar({
    required this.period,
    required this.minor,
    required this.inProgress,
    required this.hasData,
  });
  final ChartPeriod period;
  final int minor;
  final bool inProgress;

  /// False for a slot that ends before the first day with data.
  final bool hasData;
}

final class CategoryPagePeriods {
  const CategoryPagePeriods({required this.bars, required this.budgetLine});
  final List<CategoryPageBar> bars;

  /// The category's budget in this currency; only for cycle buckets.
  final Money? budgetLine;
}

typedef CategoryPlace = ({String key, String name, Money amount, int count});

/// Where it goes (FR-CHT-17).
final class CategoryPagePlaces {
  const CategoryPagePlaces({
    required this.top,
    required this.noPlace,
    required this.noPlaceCount,
    required this.other,
    required this.cashNote,
  });

  /// At most five, biggest first.
  final List<CategoryPlace> top;

  /// Rows without any place name; null unless > 0.
  final Money? noPlace;
  final int noPlaceCount;

  /// Slice minus the rows above; null unless > 0.
  final Money? other;

  /// `sys:cash`: show the cash note instead of places (EC-94).
  final bool cashNote;
}
