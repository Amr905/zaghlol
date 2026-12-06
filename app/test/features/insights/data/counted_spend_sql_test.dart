// T-409: the shared fragments are the text the repository used before they
// moved, character for character.

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/insights/data/counted_spend_sql.dart';

void main() {
  test('fragments keep their original text', () {
    expect(
      countedLocalMsSql,
      '(t.occurred_at + t.occurred_tz_offset_min * 60000)',
    );
    expect(countedLocalDaySql, '($countedLocalMsSql / 86400000)');
    expect(
      countedSpendDirectionsSql,
      "t.direction IN ('expense', 'fee', 'transfer_out')",
    );
    expect(
      countedIncomeDirectionsSql,
      "t.direction IN ('income', 'transfer_in', 'refund')",
    );
    expect(countedStatusSql, "t.status IN ('posted', 'pending')");
    expect(
      countedDayBoundsSql,
      't.occurred_at >= ? AND t.occurred_at < ? '
      'AND ($countedLocalMsSql / 86400000) BETWEEN ? AND ?',
    );
    expect(countedExternalSql('t'), startsWith('(t.is_internal = 0 OR '));
  });
}
