// T-422 (FR-FEE-06): the v9 → v10 step, frozen. Additive, no rebuild, no
// backfill: two `ALTER TABLE transactions ADD COLUMN` statements, NULL for
// every existing row (SQLite tests each new CHECK against them, which NULL
// passes; the source column goes first because the id column's CHECK reads
// it). NULL means "never marked as a fee by the user": a parser fee, or a
// row marked before v10, so "Not a fee" on it makes it uncategorised.
// A failure of either statement aborts the step and the opener restores the
// byte-identical v9 file.
//
// Never edit: a later schema change is a new version with its own step. A
// test checks the statements against the committed v9 and v10 dumps.

// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes

/// The columns v10 adds to `transactions`, as `ALTER TABLE` statements, in
/// order.
const List<String> v10AddTransactionColumns = [
  r"""ALTER TABLE "transactions" ADD COLUMN "pre_fee_category_source" TEXT CHECK (pre_fee_category_source IS NULL OR pre_fee_category_source IN ('user', 'user_rule', 'catalog', 'heuristic', 'none', 'ai'))""",
  r"""ALTER TABLE "transactions" ADD COLUMN "pre_fee_category_id" TEXT CHECK (pre_fee_category_id IS NULL OR pre_fee_category_source IS NOT NULL)""",
];
