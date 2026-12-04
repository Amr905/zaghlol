// T-391 (D-104): the fees read model. Pure Dart. Money is integer minor units
// in one currency; nothing here adds two currencies (BR-FEE-03).

import 'package:zaghlol_domain/zaghlol_domain.dart';

/// One fee shown on the radar: a `fee` transaction, or a fee stated inside
/// the amount of [txnId] (BR-FEE-02, [included]).
final class FeeEntry {
  const FeeEntry({
    required this.txnId,
    required this.type,
    required this.amount,
    required this.occurredAt,
    required this.included,
    this.label,
  });

  /// The transaction to open: the fee row itself, or the parent of a note.
  final String txnId;

  /// One of `FeeTypeCode.values`.
  final String type;
  final Money amount;
  final DateTime occurredAt;

  /// Stated inside the parent's amount (a note), not a row of its own.
  final bool included;

  /// Merchant or description of [txnId], when it has one.
  final String? label;
}

/// Count and total of one fee type in one currency.
final class FeeTypeStat {
  const FeeTypeStat({
    required this.type,
    required this.count,
    required this.total,
  });
  final String type;
  final int count;
  final Money total;
}

/// The fees of one currency in one period.
final class FeesSummary {
  const FeesSummary({
    required this.currency,
    required this.entries,
    required this.byType,
    this.previousTotal,
  });

  final Currency currency;
  final List<FeeEntry> entries;

  /// Largest total first.
  final List<FeeTypeStat> byType;

  /// The total of the previous period; null when it had no fee (first
  /// cycle: the comparison is hidden).
  final Money? previousTotal;

  int get count => entries.length;

  Money get total =>
      Money(currency, entries.fold<int>(0, (a, e) => a + e.amount.minor));

  bool get isEmpty => entries.isEmpty;

  /// More than one type: the split bar is worth drawing.
  bool get hasSplit => byType.length > 1;

  /// This period minus the previous, null when there is nothing to compare.
  int? get deltaMinor =>
      previousTotal == null ? null : total.minor - previousTotal!.minor;
}

/// Groups [entries] (one currency) into [FeesSummary].
FeesSummary summarizeFees(
  Currency currency,
  List<FeeEntry> entries, {
  Money? previousTotal,
}) {
  final counts = <String, int>{};
  final sums = <String, int>{};
  for (final e in entries) {
    counts[e.type] = (counts[e.type] ?? 0) + 1;
    sums[e.type] = (sums[e.type] ?? 0) + e.amount.minor;
  }
  final stats = [
    for (final t in sums.keys)
      FeeTypeStat(type: t, count: counts[t]!, total: Money(currency, sums[t]!)),
  ]..sort((a, b) => b.total.minor.compareTo(a.total.minor));
  return FeesSummary(
    currency: currency,
    entries: entries,
    byType: stats,
    previousTotal: previousTotal,
  );
}

enum FeeTipKind { atm, fx }

/// The one tip, from the user's own fees: no bank, product or provider is
/// named (FR-FEE-03). Null when no template fits.
final class FeeTip {
  const FeeTip(this.kind, this.count, this.amount);
  final FeeTipKind kind;
  final int count;
  final Money amount;
}

FeeTip? feeTipOf(FeesSummary s) {
  FeeTypeStat? find(String t) {
    for (final x in s.byType) {
      if (x.type == t) return x;
    }
    return null;
  }

  final atm = find('atm');
  if (atm != null && atm.count >= 2) {
    return FeeTip(FeeTipKind.atm, atm.count, atm.total);
  }
  final fx = find('fx');
  if (fx != null) return FeeTip(FeeTipKind.fx, fx.count, fx.total);
  return null;
}

/// What S-12 shows about one transaction's fee.
sealed class TxnFeeInfo {
  const TxnFeeInfo();
}

/// The transaction is itself a fee row.
final class TxnIsFee extends TxnFeeInfo {
  const TxnIsFee(this.type);
  final String type;
}

/// A fee is stated inside the transaction's amount.
final class TxnHasFeeNote extends TxnFeeInfo {
  const TxnHasFeeNote(this.type, this.fee);
  final String type;
  final Money fee;
}
