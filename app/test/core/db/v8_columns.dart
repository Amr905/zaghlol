// T-309: the columns schema v8 added to `transactions` (appended, defaults
// 0 / NULL / NULL on every older row). Older migration tests compare rows
// without them, after checking the defaults.

import 'package:flutter_test/flutter_test.dart';

/// In the order v8 appends them.
const List<String> v8TransactionColumns = [
  'fx_rate_e9',
  'fx_rate_source',
  'amount_estimated',
];

/// [rows] of `transactions` without the v8 columns, after checking every
/// old row has the defaults (not estimated, no rate, no source).
List<Map<String, Object?>> withoutV8Columns(List<Map<String, Object?>> rows) {
  for (final r in rows) {
    expect(r['amount_estimated'], 0);
    expect(r['fx_rate_e9'], isNull);
    expect(r['fx_rate_source'], isNull);
  }
  return [
    for (final r in rows)
      {...r}..removeWhere((k, _) => v8TransactionColumns.contains(k)),
  ];
}
