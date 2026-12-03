// T-381 (PLAN-AHEAD, D-102/D-104/D-105/D-106): the v8 → v9 step, frozen.
// Additive, no rebuild:
// 1. `ALTER TABLE transactions ADD COLUMN fee_type` (NULL for every existing
//    row; SQLite tests the new CHECK against them, which NULL passes);
// 2. create `goals`, `goal_entries` and its two indexes, `fee_notes`,
//    `streak_days` and `recaps`, in dump order;
// 3. the one backfill: existing `fee` rows get a type, `fx` for the FX fee
//    rows T-309 wrote (`dedupe_key` `fxfee|<purchase id>`), `other` for the
//    rest. Only `fee_type` changes; no trigger reads it (`trg_txn_fts_au` is
//    `UPDATE OF` other columns) and `updated_at` is left alone.
// A failure of any statement aborts the step and the opener restores the
// byte-identical v8 file.
//
// Never edit: a later schema change is a new version with its own step. A
// test checks the statements against the committed v8 and v9 dumps.

// ignore_for_file: lines_longer_than_80_chars, prefer_single_quotes

/// The column v9 adds to `transactions`, as an `ALTER TABLE` statement.
const String v9AddFeeTypeColumn =
    r"""ALTER TABLE "transactions" ADD COLUMN "fee_type" TEXT CHECK (fee_type IS NULL OR fee_type IN ('fx', 'atm', 'transfer', 'wallet', 'card', 'late', 'other'))""";

/// The names and statements of the objects v9 adds, in creation order.
const List<(String, String)> v9AddedObjects = [
  (
    'goals',
    r"""CREATE TABLE "goals" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) BETWEEN 1 AND 64 AND instr(CAST(id AS BLOB), X'00') = 0), "name" TEXT NOT NULL CHECK (length(name) BETWEEN 1 AND 30 AND name NOT GLOB('*[' || char(1) || '-' || char(31) || char(127) || '-' || char(159) || ']*')AND instr(CAST(name AS BLOB), X'00') = 0), "icon" TEXT NOT NULL CHECK (length(icon) BETWEEN 1 AND 32 AND icon NOT GLOB '*[^a-z0-9_]*' AND instr(CAST(icon AS BLOB), X'00') = 0), "unit" TEXT NOT NULL CHECK (unit IN ('money', 'gold')), "currency" TEXT CHECK (currency IS NULL OR(currency GLOB '[A-Z][A-Z][A-Z]' AND instr(CAST(currency AS BLOB), X'00') = 0)), "karat" INTEGER CHECK (karat IS NULL OR(typeof(karat) = 'integer' AND karat IN (18, 21, 24))), "target_minor" INTEGER CHECK (target_minor IS NULL OR(typeof(target_minor) = 'integer' AND target_minor BETWEEN 1 AND 9007199254740991)), "target_date" TEXT CHECK (target_date IS NULL OR date(target_date) IS target_date), "planned_minor" INTEGER NOT NULL DEFAULT 0 CHECK (typeof(planned_minor) = 'integer' AND planned_minor BETWEEN 0 AND 9007199254740991), "reserve" INTEGER NOT NULL DEFAULT 1 CHECK (reserve IN (0, 1)), "linked_account_id" TEXT REFERENCES accounts(id)ON DELETE SET NULL, "status" TEXT NOT NULL CHECK (status IN ('active', 'reached', 'archived')), "sort_order" INTEGER NOT NULL DEFAULT 0 CHECK (typeof(sort_order) = 'integer' AND sort_order BETWEEN 0 AND 1000000), "reached_at" INTEGER CHECK (reached_at IS NULL OR typeof(reached_at) = 'integer'), "created_at" INTEGER NOT NULL CHECK (typeof(created_at) = 'integer'), "updated_at" INTEGER NOT NULL CHECK (typeof(updated_at) = 'integer'), CHECK((unit = 'money' AND currency IS NOT NULL AND karat IS NULL)OR(unit = 'gold' AND currency IS NULL AND karat IS NOT NULL)), CHECK(status <> 'reached' OR reached_at IS NOT NULL));""",
  ),
  (
    'goal_entries',
    r"""CREATE TABLE "goal_entries" ("id" TEXT NOT NULL PRIMARY KEY CHECK (length(id) BETWEEN 1 AND 64 AND instr(CAST(id AS BLOB), X'00') = 0), "goal_id" TEXT NOT NULL REFERENCES goals(id)ON DELETE CASCADE, "kind" TEXT NOT NULL CHECK (kind IN ('manual', 'txn', 'withdraw')), "amount_minor" INTEGER NOT NULL CHECK (typeof(amount_minor) = 'integer' AND amount_minor BETWEEN 1 AND 9007199254740991), "txn_id" TEXT REFERENCES transactions(id)ON DELETE CASCADE, "asset_id" TEXT REFERENCES assets(id)ON DELETE SET NULL, "entry_date" TEXT NOT NULL CHECK (date(entry_date) IS entry_date), "note" TEXT CHECK (note IS NULL OR(length(note) BETWEEN 1 AND 200 AND instr(CAST(note AS BLOB), X'00') = 0)), "created_at" INTEGER NOT NULL CHECK (typeof(created_at) = 'integer'), CHECK((kind = 'txn')=(txn_id IS NOT NULL)), UNIQUE(goal_id, txn_id));""",
  ),
  (
    'ix_goal_entries_goal_date',
    r"""CREATE INDEX ix_goal_entries_goal_date ON goal_entries (goal_id, entry_date)""",
  ),
  (
    'ix_goal_entries_txn',
    r"""CREATE INDEX ix_goal_entries_txn ON goal_entries (txn_id) WHERE txn_id IS NOT NULL""",
  ),
  (
    'fee_notes',
    r"""CREATE TABLE "fee_notes" ("txn_id" TEXT NOT NULL PRIMARY KEY REFERENCES transactions(id)ON DELETE CASCADE, "fee_minor" INTEGER NOT NULL CHECK (typeof(fee_minor) = 'integer' AND fee_minor BETWEEN 1 AND 9007199254740991), "currency" TEXT NOT NULL CHECK (currency GLOB '[A-Z][A-Z][A-Z]' AND instr(CAST(currency AS BLOB), X'00') = 0), "fee_type" TEXT NOT NULL CHECK (fee_type IN ('fx', 'atm', 'transfer', 'wallet', 'card', 'late', 'other')));""",
  ),
  (
    'streak_days',
    r"""CREATE TABLE "streak_days" ("day" TEXT NOT NULL CHECK (date(day) IS day), "currency" TEXT NOT NULL CHECK (currency GLOB '[A-Z][A-Z][A-Z]' AND instr(CAST(currency AS BLOB), X'00') = 0), "limit_minor" INTEGER NOT NULL CHECK (typeof(limit_minor) = 'integer' AND limit_minor BETWEEN 0 AND 9007199254740991), "spend_minor" INTEGER NOT NULL CHECK (typeof(spend_minor) = 'integer' AND spend_minor BETWEEN -9007199254740991 AND 9007199254740991), "kept" INTEGER NOT NULL CHECK (kept IN (0, 1)), "closed_at" INTEGER NOT NULL CHECK (typeof(closed_at) = 'integer'), PRIMARY KEY(day, currency));""",
  ),
  (
    'recaps',
    r"""CREATE TABLE "recaps" ("period_start" TEXT NOT NULL CHECK (date(period_start) IS period_start), "currency" TEXT NOT NULL CHECK (currency GLOB '[A-Z][A-Z][A-Z]' AND instr(CAST(currency AS BLOB), X'00') = 0), "payload" TEXT NOT NULL CHECK (length(CAST(payload AS BLOB)) <= 16384 AND CASE WHEN json_valid(payload) THEN json_type(payload) = 'object' ELSE 0 END), "created_at" INTEGER NOT NULL CHECK (typeof(created_at) = 'integer'), "seen_at" INTEGER CHECK (seen_at IS NULL OR typeof(seen_at) = 'integer'), PRIMARY KEY(period_start, currency));""",
  ),
];

/// The `fee_type` backfill of the existing fee rows, in order.
const List<String> v9FeeTypeBackfill = [
  r"""UPDATE "transactions" SET "fee_type" = 'fx' WHERE direction = 'fee' AND fee_type IS NULL AND dedupe_key LIKE 'fxfee|%'""",
  r"""UPDATE "transactions" SET "fee_type" = 'other' WHERE direction = 'fee' AND fee_type IS NULL""",
];
