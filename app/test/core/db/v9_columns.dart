// T-381: the column schema v9 added to `transactions` (appended, NULL on
// every older row that is not a fee). Older migration tests compare rows
// without it, after checking it.

import 'package:flutter_test/flutter_test.dart';

/// In the order v9 appends them.
const List<String> v9TransactionColumns = ['fee_type'];

/// [rows] of `transactions` without the v9 column, after checking that no
/// row older than v8 got a fee type (their samples hold no fee rows).
List<Map<String, Object?>> withoutV9Columns(List<Map<String, Object?>> rows) {
  for (final r in rows) {
    expect(r['fee_type'], isNull);
  }
  return [
    for (final r in rows)
      {...r}..removeWhere((k, _) => v9TransactionColumns.contains(k)),
  ];
}
