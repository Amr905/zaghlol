// T-391: the pure fee rules: grouping per type, the comparison and the tip.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');

FeeEntry e(String type, int minor, {bool included = false}) => FeeEntry(
  txnId: 't$minor$type',
  type: type,
  amount: Money(egp, minor),
  occurredAt: DateTime.utc(2026, 11, 3),
  included: included,
);

void main() {
  test('groups by type, largest first, exact integer sums', () {
    final s = summarizeFees(egp, [
      e('atm', 1500),
      e('atm', 1500),
      e('fx', 11000),
      e('transfer', 333),
    ]);
    expect(s.byType.map((t) => t.type), ['fx', 'atm', 'transfer']);
    expect(s.byType[1].count, 2);
    expect(s.byType[1].total.minor, 3000);
    expect(s.total.minor, 14333);
    expect(s.hasSplit, isTrue);
  });

  test('one type only: no split; empty summary is empty', () {
    expect(summarizeFees(egp, [e('atm', 1)]).hasSplit, isFalse);
    expect(summarizeFees(egp, const []).isEmpty, isTrue);
  });

  test('comparison: null without a previous period', () {
    final s = summarizeFees(egp, [e('atm', 500)]);
    expect(s.deltaMinor, isNull);
    final t = summarizeFees(egp, [
      e('atm', 500),
    ], previousTotal: Money(egp, 800));
    expect(t.deltaMinor, -300);
  });

  test('tip: two or more ATM fees, else foreign-currency, else none', () {
    final atm = feeTipOf(summarizeFees(egp, [e('atm', 1500), e('atm', 1500)]));
    expect(atm!.kind, FeeTipKind.atm);
    expect(atm.count, 2);
    expect(atm.amount.minor, 3000);
    expect(
      feeTipOf(summarizeFees(egp, [e('atm', 1500), e('fx', 400)]))!.kind,
      FeeTipKind.fx,
    );
    expect(feeTipOf(summarizeFees(egp, [e('atm', 1500)])), isNull);
    expect(feeTipOf(summarizeFees(egp, [e('transfer', 5)])), isNull);
  });
}
