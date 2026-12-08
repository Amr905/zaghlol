// T-427: an unpaid due before today is "overdue" and comes first; ordinary
// dues keep their order, and money-in-window sums ignore the overdue one.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  final egp = Currency.of('EGP');
  UpcomingDue due(String id, CivilDate d, {bool overdue = false}) =>
      UpcomingDue(
        itemId: id,
        name: id,
        kind: 'bill',
        date: d,
        amount: Money(egp, 100),
        overdue: overdue,
      );
  final today = CivilDate(2026, 12, 6);

  test('overdue dues come first, oldest first, then the soonest', () {
    final all = [
      due('b', CivilDate(2026, 12, 8)),
      due('rent', CivilDate(2026, 12, 1), overdue: true),
      due('a', CivilDate(2026, 12, 7)),
      due('gym', CivilDate(2026, 11, 20), overdue: true),
    ];
    expect(
      [for (final d in nextDues(all, today)) d.itemId],
      ['gym', 'rent', 'a'],
    );
  });

  test('a past due that is not flagged overdue is still dropped', () {
    final all = [due('old', CivilDate(2026, 12, 1)), due('a', today)];
    expect([for (final d in nextDues(all, today)) d.itemId], ['a']);
  });

  test('duesUntil does not count the overdue due', () {
    final all = [
      due('rent', CivilDate(2026, 12, 1), overdue: true),
      due('a', CivilDate(2026, 12, 8)),
    ];
    expect(duesUntil(all, today, CivilDate(2026, 12, 31), egp).minor, 100);
  });
}
