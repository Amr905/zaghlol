// T-409: the SQL fragments that decide which rows a chart counts, shared so
// the chart repository and the compare / drill queries (T-412) use one text.
// Moved out of `chart_repository.dart` unchanged: the generated SQL is the
// same, character for character (pinned by `counted_spend_sql_test.dart`).
// Hidden accounts (`accountCountsSql`) stay in `core/db/excluded_accounts_sql`.

import '../../../core/db/excluded_accounts_sql.dart';

/// Milliseconds of the local clock of row `t`, from its own stored offset.
const String countedLocalMsSql =
    '(t.occurred_at + t.occurred_tz_offset_min * 60000)';

/// Local epoch day of row `t` (BR-FX-03).
const String countedLocalDaySql = '($countedLocalMsSql / 86400000)';

/// Directions that are spend.
const String countedSpendDirectionsSql =
    "t.direction IN ('expense', 'fee', 'transfer_out')";

/// Directions that are income.
const String countedIncomeDirectionsSql =
    "t.direction IN ('income', 'transfer_in', 'refund')";

/// Statuses that count.
const String countedStatusSql = "t.status IN ('posted', 'pending')";

/// Not an internal transfer leg (D-101: a leg whose partner is on a hidden
/// account counts).
String countedExternalSql([String t = 't']) => isExternalSql(t);

/// The local-day bounds of a period, with the placeholders in the order
/// `[from - maxOffset, to + 1 day + maxOffset, fromDay, toDay]`.
const String countedDayBoundsSql =
    't.occurred_at >= ? AND t.occurred_at < ? '
    'AND $countedLocalDaySql BETWEEN ? AND ?';
