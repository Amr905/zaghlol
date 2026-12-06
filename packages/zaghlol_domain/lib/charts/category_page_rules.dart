// T-414 (CHARTS-PLUS §3.5, BR-CHT-10): the one tip line of the category page.
// Pure; integer minor units of one currency, basis points, no double.

import '../money/rounding.dart';
import 'compare_rules.dart';

/// Which tip template applies.
enum CategoryTipKind {
  /// One place is a third or more of the category.
  bigPlace,

  /// A place with many transactions: "two fewer a week" saving.
  placeCount,

  /// The category moved by 10 % or more against the previous period.
  change,

  /// The generic "cut a little" tip (never for essentials).
  cut,

  /// The uncategorised page: "put these in a category".
  uncategorised,
}

/// A tip with the user's own values; the UI picks the template by [kind].
final class CategoryTip {
  const CategoryTip({
    required this.kind,
    this.placeKey,
    this.placeSum,
    this.shareBp,
    this.saving,
    this.changeBp,
  });

  final CategoryTipKind kind;

  /// The place the tip is about (bigPlace, placeCount).
  final String? placeKey;
  final int? placeSum;

  /// The place's share of the slice, basis points (bigPlace).
  final int? shareBp;

  /// Monthly saving estimate in minor units, always shown with "≈".
  final int? saving;

  /// Change against the previous period in basis points (change).
  final int? changeBp;

  @override
  bool operator ==(Object other) =>
      other is CategoryTip &&
      other.kind == kind &&
      other.placeKey == placeKey &&
      other.placeSum == placeSum &&
      other.shareBp == shareBp &&
      other.saving == saving &&
      other.changeBp == changeBp;

  @override
  int get hashCode =>
      Object.hash(kind, placeKey, placeSum, shareBp, saving, changeBp);

  @override
  String toString() => 'CategoryTip($kind)';
}

/// A place counts as "big" from this share (33 %, in basis points).
const int bigPlaceBp = 3300;

/// A place needs this many transactions for the saving estimate.
const int placeCountMin = 8;

/// A change of this many basis points (10 %) is worth a line.
const int categoryChangeBp = 1000;

/// The first rule that applies, or null (no card). [topPlace] is the biggest
/// named place of the category (null when none); [previousMinor] the same
/// category in the previous period (null or <= 0: no comparison).
CategoryTip? categoryTip({
  required bool uncategorised,
  required bool essential,
  required bool currentPeriod,
  required int sliceMinor,
  ({String key, int sum, int count})? topPlace,
  int? previousMinor,
}) {
  if (uncategorised) {
    return const CategoryTip(kind: CategoryTipKind.uncategorised);
  }
  final place = topPlace != null && topPlace.key.isNotEmpty && topPlace.sum > 0
      ? topPlace
      : null;
  // Rule 2's condition; also adds the saving to rule 1.
  final saving = place != null && !essential && place.count >= placeCountMin
      ? roundDiv(
          BigInt.from(place.sum) * BigInt.from(8),
          BigInt.from(place.count),
          MoneyRounding.halfAwayFromZero,
        ).toInt()
      : null;
  if (place != null &&
      sliceMinor > 0 &&
      BigInt.from(place.sum) * BigInt.from(10000) >=
          BigInt.from(bigPlaceBp) * BigInt.from(sliceMinor)) {
    return CategoryTip(
      kind: CategoryTipKind.bigPlace,
      placeKey: place.key,
      placeSum: place.sum,
      shareBp: roundDiv(
        BigInt.from(place.sum) * BigInt.from(10000),
        BigInt.from(sliceMinor),
        MoneyRounding.halfAwayFromZero,
      ).toInt(),
      saving: saving,
    );
  }
  if (saving != null) {
    return CategoryTip(
      kind: CategoryTipKind.placeCount,
      placeKey: place!.key,
      placeSum: place.sum,
      saving: saving,
    );
  }
  if (previousMinor != null && previousMinor > 0) {
    final bp = changeBp(sliceMinor, previousMinor);
    if (bp.abs() >= categoryChangeBp) {
      return CategoryTip(kind: CategoryTipKind.change, changeBp: bp);
    }
  }
  if (!essential && currentPeriod) {
    return const CategoryTip(kind: CategoryTipKind.cut);
  }
  return null;
}
