// T-391 (FR-FEE-04, M-1): the one rule for "Mark as a fee", shared by the
// DAO write and the S-12 menu check. Marking turns `expense` into `fee`,
// and the cash cover, the status matcher and the reimbursement links read
// `expense` only, so only a plain posted card/bank expense may be marked:
// posted, not internal, not on a cash account, not `sys:cash`, not part of
// an exchange or transfer pair, no offset link, no split. Alias: `t`.

const String feeMarkableWhere =
    "t.direction = 'expense' AND t.deleted_at IS NULL "
    "AND t.status = 'posted' AND t.is_internal = 0 "
    "AND coalesce(t.category_id, '') <> 'sys:cash' "
    'AND NOT EXISTS (SELECT 1 FROM accounts a WHERE a.id = t.account_id '
    "AND a.kind = 'cash') "
    'AND NOT EXISTS (SELECT 1 FROM transfer_pairs p '
    'WHERE p.out_txn_id = t.id OR p.in_txn_id = t.id) '
    'AND NOT EXISTS (SELECT 1 FROM offset_links l '
    'WHERE l.expense_txn_id = t.id OR l.source_txn_id = t.id) '
    'AND NOT EXISTS (SELECT 1 FROM split_participants s '
    'WHERE s.expense_txn_id = t.id)';
