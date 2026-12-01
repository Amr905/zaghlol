// T-309 (D-97): the v7 → v8 step, frozen. Additive, no rebuild: three
// `ALTER TABLE transactions ADD COLUMN`s, in this order (the CHECK of
// `amount_estimated` reads `fx_rate_e9`, so the rate column comes first).
// Every existing row gets `fx_rate_e9` NULL, `fx_rate_source` NULL and
// `amount_estimated` 0; SQLite tests the new CHECKs against the existing
// rows, which all pass with those values. A failure of any statement aborts
// the step and the opener restores the byte-identical v7 file.
//
// Never edit: a later schema change is a new version with its own step. A
// test checks the statements against the committed v7 and v8 dumps.

// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes

/// The columns v8 adds to `transactions`, as `ALTER TABLE` statements, in
/// order.
const List<String> v8AddTransactionColumns = [
  r"""ALTER TABLE "transactions" ADD COLUMN "fx_rate_e9" INTEGER CHECK (fx_rate_e9 IS NULL OR(typeof(fx_rate_e9) = 'integer' AND fx_rate_e9 BETWEEN 1 AND 9007199254740991))""",
  r"""ALTER TABLE "transactions" ADD COLUMN "fx_rate_source" TEXT CHECK (fx_rate_source IS NULL OR fx_rate_source IN ('bank', 'daily', 'user'))""",
  r"""ALTER TABLE "transactions" ADD COLUMN "amount_estimated" INTEGER NOT NULL DEFAULT 0 CHECK (amount_estimated IN (0, 1) AND(amount_estimated = 0 OR(original_amount_minor IS NOT NULL AND fx_rate_e9 IS NOT NULL)))""",
];
