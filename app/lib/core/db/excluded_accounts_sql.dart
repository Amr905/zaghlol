// T-373 (D-100 2): "not mine" accounts are stored hidden (`is_hidden = 1`)
// and their transactions are kept but never counted. One set of SQL
// fragments so every total, budget, chart, insight, salary check and Ask
// answer reads the rule the same way (no schema change; the rule lives in
// the queries). Pure strings, no I/O, nothing logged.
//
// Counted: `accountCountsSql` (the row's account is not hidden).
// Transfers: a transfer whose other leg sits on a hidden account is money
// to or from somebody else, so the visible leg is ordinary income or spend
// (`isInternalSql` is false, `isExternalSql` is true for it).
// Not filtered (by design): the transaction list, search, export, the
// duplicate check, and the account's own ledger.

/// The partner leg of the pair `t` belongs to sits on a hidden account.
String partnerHiddenSql(String t) =>
    'EXISTS (SELECT 1 FROM transfer_pairs xp '
    'JOIN transactions xo ON xo.id = '
    'CASE WHEN xp.out_txn_id = $t.id THEN xp.in_txn_id ELSE xp.out_txn_id END '
    'JOIN accounts xa ON xa.id = xo.account_id '
    'WHERE xp.id = $t.transfer_pair_id AND xa.is_hidden = 1)';

/// The row of alias [t] is on an account that counts (not "not mine").
String accountCountsSql(String t) =>
    '$t.account_id NOT IN (SELECT id FROM accounts WHERE is_hidden = 1)';

/// An internal transfer leg for totals: flagged internal and the other leg
/// is not on a hidden account.
String isInternalSql(String t) =>
    '($t.is_internal = 1 AND NOT ${partnerHiddenSql(t)})';

/// Not an internal leg for totals (the opposite of [isInternalSql]).
String isExternalSql(String t) =>
    '($t.is_internal = 0 OR ${partnerHiddenSql(t)})';
