// T-434: the columns schema v10 added to `transactions` (appended, NULL on
// every older row). Older migration tests compare rows without them, after
// checking them.

import 'package:flutter_test/flutter_test.dart';

/// In the order v10 appends them.
const List<String> v10TransactionColumns = [
  'pre_fee_category_source',
  'pre_fee_category_id',
];

/// [rows] of `transactions` without the v10 columns, after checking that
/// every older row has them NULL (no row older than v10 was marked by T-434).
List<Map<String, Object?>> withoutV10Columns(List<Map<String, Object?>> rows) {
  for (final r in rows) {
    for (final c in v10TransactionColumns) {
      expect(r[c], isNull, reason: c);
    }
  }
  return [
    for (final r in rows)
      {...r}..removeWhere((k, _) => v10TransactionColumns.contains(k)),
  ];
}
