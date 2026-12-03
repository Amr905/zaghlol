> Renamed from `batch-106.md` on 2026-12-04: the PO-phone-feedback lane reused batch number 106 for T-403 and its report replaced this one on `main`. M10 batches are now numbered M10-<n>.

# Batch review — batch 106 (`batch/2026-12-03-106`)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers security for T-381) |
| Date | 2026-12-03 |
| Diff | `git diff origin/main...origin/batch/2026-12-03-106` (head `883f9c29`) |
| Tasks | T-380 (docs), T-381 (C4), T-382 (C3), T-383 (C3), T-385 (C3) |

## Verdicts

| Task | Verdict | Blocking findings |
|------|---------|-------------------|
| T-380 | APPROVED | none |
| T-381 | APPROVED | none (security: no High/Medium) |
| T-382 | APPROVED | none |
| T-383 | APPROVED | none |
| T-385 | **CHANGES_REQUESTED** | M-1 (an included fee is counted twice) |

## Checks run (this worktree)

| Check | Result |
|-------|--------|
| `packages/zaghlol_domain` `dart test` | 670 passed |
| `packages/zaghlol_parsing` `dart test` | 2334 passed |
| `tools/registry_lint` `dart test` + `registry_lint.dart` | 8 passed; 1483/1483 fixtures, 0 findings. A first run flagged one `slowMatch` on `aaib.card_purchase.ar`, a timing finding on a busy machine. It did not come back on the rerun, and the template was not changed in this batch. |
| `app`: `test/core/db test/core/settings test/features/backup test/features/budget test/features/ask/application` | 1591 passed, 1 skipped |
| `flutter analyze` (app, domain) | clean |
| `dart format --set-exit-if-changed` (packages, app/lib, app/test) | 0 changed |
| `app/tool/generate_drift.sh` | regenerating gives no diff: `app_schema.g.dart`, `app_schema.steps.dart` and `drift_schema_v9.json` match the sources. The large `.g.dart` churn is class reordering, not hand edits. |
| `copy_deck_check.py docs/02-design/copy-deck.md` | 9 E / 12 W, the same set as on `main` (compared line by line) |

---

## T-380 — PLAN-AHEAD docs (docs-only) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Copy deck check passes | PASS (no new findings) | The findings are identical to `main` (the 9 errors are older ones). |
| SRS rows point to the addendum, no duplicated requirement text | PASS | `requirements.md`: change-log 1.17, D-102…D-109 rows are one-line pointers, §5.2/§6/§12/§14 rows point to `plan-ahead.md`. BR-BUD-03 carries the set-aside text, as the scope asks. |
| Reused keys not redefined | PASS | `home_prompt_finishSetup`, `commonAmountsHide/Show` are listed as reused and have no rows in Part 5. |
| «شهر» not «دورة»; "month" in EN | PASS | Part 5 contains no «دورة» or "cycle" in any string. |
| Never claims "no server" | PASS | `insights_fees_footer` claims only that the fee data stays on the phone (5.Q item 3). |
| No jokes on money moments | PASS | Money sheets, notifications and the forecast warning carry no emoji or joke. The joke-like lines are only mascot lines and `insights_recap_quietDay`. |

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `docs/02-design/copy-deck.md:3356` vs `:3371` | The same figure (BR-GOAL-02 "needed per period") is "{monthly} في الشهر / a month" in `money_goals_itemLeft` but "محتاج كل قبض / Needed each payday" in `money_goalDetail_needed`, and `mascot_goal_onTrack` counts "قبض / paydays". The period has two names. | Pick one ("month", per D-84) for the needed-per-period figure. Follow-up for T-058. |
| 2 | minor | `docs/02-design/copy-deck.md:3466` | `insights_recap_quietDay` hard-codes «ولا جنيه» / "nothing spent". Recaps are per currency (FR-RCP-06), so a USD recap would say "not a pound". The line also assumes the quietest day had zero spend. | Make it currency-neutral («ولا مليم» / or an `{amount}` variant), plus a variant for a non-zero quietest day. Follow-up. |
| 3 | nit | `docs/02-design/copy-deck.md:3402`, `:3405`, `:3360` | {goal} gets a feminine verb in `mascot_goal_onTrack` («فاضلها») and masculine ones in `mascot_goal_behind` («محتاج») and `mascot_goal_reached` («اتقفل»). «اتقفل» ("closed") for "Reached" also reads oddly. | Native-speaker review (T-058). |
| 4 | nit | `docs/02-design/copy-deck.md:3425` | `mascot_forecast_low` uses Rive `shocked` for a calm warning. FR-FCST-03 asks for a "calm Captain Zaghlol message". | Consider `tourGuide`. PO/UX call. |

---

## T-381 — Schema v9, migration, DAOs (C4) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| v8 → v9 and v1 → v9 on populated fixtures; a failing statement restores the byte-identical v8 file | PASS | `migration_v9_test.dart`: "v8 → v9 through the opener …" (both executors; every v8 column of every row byte-identical, incl. rowid), "v1 → v9 …", and three "a failing v8 → v9 step … DB_MIGRATION_FAILED(restored)" cases (stray table, stray column, trigger aborting the backfill), each checking the file snapshot, `user_version = 8` and the rows. |
| Negative proofs (≤ 3) | PASS | `plan_ahead_daos_test.dart` group "negative proofs" (fee type outside the list; gold goal with currency; duplicate (goal, txn)). |
| No rebuild; only the `fee_type` backfill changes rows | PASS | "the frozen v8 → v9 step …" checks the dumps: only `transactions` changes, and its v9 SQL equals the v8 SQL plus `fee_type`. No DROP. Both UPDATEs are `SET "fee_type" … WHERE direction = 'fee' AND fee_type IS NULL`. |
| DAOs, settings | PASS | `plan_ahead_daos_test.dart`, `settings_repository_test.dart`, `schema_audit_test.dart`. |
| No `double`; nothing sent to the backend | PASS | DAOs take `Money` / int milligrams; no network code touched. |

### Answer to the Lead's question 1
**The step is additive and safe on a populated database.** `_from8To9` (`app_database.dart:229`) runs one `ALTER TABLE … ADD COLUMN` (nullable, CHECK passes NULL), then five `CREATE TABLE` and two `CREATE INDEX`, then two UPDATEs. All of them run inside the opener's upgrade transaction with the existing pre-migration copy. There is no table rebuild. The UPDATEs touch only `fee_type` and only `direction = 'fee'` rows. `updated_at` is not touched, and `trg_txn_fts_au` is `UPDATE OF` other columns, so no FTS churn. The test's trigger case proves that a failed backfill restores the v8 file. The populated fixture includes `fxfee|` keys, a key that contains `fxfee|` only in the middle (`k|fxfee|x` → `other`, so the prefix test is right), and a soft-deleted fee row.

**The builder's extras are acceptable:**
- **Extra CHECKs** (typeof, ranges, NUL, date, slug, JSON object ≤ 16 KiB, `(kind='txn') = (txn_id IS NOT NULL)`, `reached ⇒ reached_at`). They apply only to new, empty tables, so they cannot fail on existing data. They follow the house style of `financial_c.drift` and agree with what the DAOs write: `markReached` sets `reached_at`, `reactivate` clears it together with the status. Recorded in the as-built note in `plan-ahead.md` §2.
- **`ix_goal_entries_txn` (partial, `txn_id IS NOT NULL`).** §2's prose counts two `CREATE INDEX` but spells out only one. This index serves the ON DELETE CASCADE from `transactions` and the "is this transaction in a goal" look-up, so it is the right second one.
- **Lower-case currency in the per-currency settings key** (`forecast.warn_below.egp`). Setting keys are `[a-z0-9_.]`, and the accessor is the only way to build the key (`settings_keys.dart:616`), so it maps one-to-one. Spec updated in the as-built note.
- **Five tables in `backedUpTables`.** Required by FR-GOAL-09, and needed because the snapshot-tables test makes every table pick a side. Restoring v6/v7 backups was updated to expect the v9 tables empty (`backup_restore_test.dart`), and those tests pass. T-399 still owns the round-trip tests. Order is safe for FKs (goals after accounts/assets/transactions, entries after goals).

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/core/db/daos/fee_notes_dao.dart:15` | The constants class is named `FeeType`, the same name as the enum `FeeType` that `zaghlol_parsing` now exports (T-385). This is the same clash the Lead fixed for `GoalEntryKind`. T-390 (ingestion) will import both and get an ambiguous-import error. It also repeats the wire list. | Rename to `FeeTypeCode` (like `GoalEntryKindCode`) in this fix round or in T-390. Optionally derive `values` from the parsing enum's `wire` names in one place. |
| 2 | nit | `app/lib/core/db/daos/goal_entries_dao.dart:37` | `addMoney(kind: txn, txnId: …)` does not check that the transaction's currency matches the goal's. The amount is checked, the linked row is not. | Leave to T-386/T-387 (the assign flow). Note it there. |

### Security (C4)
| # | Rating | Finding |
|---|--------|---------|
| S-1 | Info | No logging in any new DAO (goal names are user text). All writes go through `guardWrite`, and failures carry codes only (`GoalWriteException`). |
| S-2 | Info | All new data lives in the SQLCipher database. The five tables join the encrypted backup, as FR-BAK-06 requires. Nothing new reaches the backend (no network imports in the diff). |
| S-3 | Info | `recaps.payload` is capped at 16 KiB as a JSON object, which bounds what a later recap builder can store. |

No High, Medium or Low findings.

---

## T-382 — Goals domain; `safeToSpend(setAside)` (C3) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Set-aside ∈ [0, planned]; `safeToSpend` monotone in set-aside; needed × monthsLeft ≥ remaining; SRS example 2,200 / 7 days / 310 → 270 | PASS | `goal_rules_test.dart` "properties (seeded)" (4 tests) and "SRS FR-GOAL-05 … -> 270"; FR-GOAL-04 example 3,417. |
| No `double`; existing `safeToSpend` tests updated, none deleted | PASS | `cycle_totals_test.dart`: every call gains `setAside: Money.zero(egp)`, no assertion changed or removed. |

### Answer to the Lead's question 2
- **`safeToSpend` is correct.** `left = budget − spend − setAside`, clamped at 0, then floor-divided by the days left (`safe_to_spend.dart:31`), which matches §3.1 and the amended BR-BUD-03. `Money` subtraction throws `CurrencyMismatch` on a wrong-currency `setAside`. With `setAside = 0` the expression equals the old one, so behaviour is unchanged.
- **Both callers pass `Money.zero(c)`.** These are `cycle_overview.dart:75` and `plan_executor.dart:684`. Each `c` is the same currency as the budget in that loop. A grep finds no other production caller; the widget snapshot builder doesn't call it yet and gets it in T-386 per §4. The ask/budget suites pass unchanged.
- **The `GoalEntryKindCode` rename (`883f9c29`) is correct and complete.** It touches only the DAO class and its test, and leaves no other references (grep). Both names now coexist: domain enum `GoalEntryKind { manual, transaction, withdraw }`, DB codes `manual/txn/withdraw`.
- **The goal rules match §3.1–3.2.** `goalSetAside` excludes inactive, reserve-off, linked, gold and other-currency goals (EC-74). The in-cycle net is floored at 0 before `planned − net`, so the result lies in [0, planned]. `monthsLeft` counts periods from today's period while their start ≤ target, with a minimum of 1. `neededPerPeriod` uses ceil on `mulDiv`. Milestone arithmetic stays in int64 for values up to 2^53 (the DB cap).

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | nit | `packages/zaghlol_domain/lib/goals/goal_rules.dart:14` | `GoalEntry` accepts `minor == 0`, but the DB requires ≥ 1. Harmless here. | Optional: `minor < 1`. |
| 2 | nit | `packages/zaghlol_domain/lib/goals/goal_rules.dart:151` | Past the 1200-cycle cap the function returns 1201, not 1200. | Cosmetic. |
| 3 | nit | `packages/zaghlol_domain/lib/goals/goal_rules.dart:8` | The domain uses `transaction` where the DB uses `txn`. T-386 needs a mapping. | Note it for T-386. |

---

## T-383 — Forecast domain (C3) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Property: series = brute-force day loop | PASS | `forecast_test.dart` "property: series equals brute-force day loop". |
| A due never counted twice; empty inputs flat; mixing currencies throws | PASS | "a due is never counted twice …", "empty inputs give a flat series", "mixed currencies throw". |
| No `double`; nothing sent | PASS | `Money` throughout; pure Dart. |

The code matches §3.3. Day 0 takes `setAside` and its items with no everyday spend. Items outside the window are skipped before de-duplication, so an out-of-window copy cannot hide an in-window item. De-duplication keeps the first item per id, and the sort is stable by explicit input position. The tightest day is the earliest minimum, and "below" is strict. The horizon is limited to 1..35 days, and negative amounts are refused.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | nit | `packages/zaghlol_domain/lib/forecast/forecast.dart:137` | Day 0's `hasEstimate` starts as `everydayIsEstimate`, but day 0 has no everyday spend. Day 0 then shows "≈" for an exact figure. Every forecast figure carries "≈" anyway (FR-FCST-06), so the UI impact is nil. | Optional: start day 0 at `false`. |
| 2 | nit | same file | De-duplication is per list. The same id in both `dues` and `incomes` counts once in each. | Document it or ignore it (ids come from different sources). |

---

## T-385 — Fee type classifier, registry `feeType` / `feeIncluded` (C3) — CHANGES_REQUESTED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| ≥ 2 fixtures per fee type, AR and EN | PASS | `fee_type_test.dart` group "fixture coverage per fee type" (7 types × ≥ 2, `ar` + `en`). 48 NBE + 8 e& money fixtures; FX reuses the T-309 fixtures. All bodies are synthetic (`SYNTH*`, `**4567`). |
| The generic parser never reports an included fee | PASS | See question 3 below. |
| Registry lint and all existing fixtures green | PASS | 1483/1483. The guard config `registryVersion` was bumped with the manifest. |
| No `double`; nothing sent | PASS | — |

### Answer to the Lead's question 3
- **The generic parser proof is sound, and it is structural.** `ParsedFields` (the only type that carries `feeType` / `feeIncluded`) is built only by the template path (`parsing_pipeline.dart:410`) and by the receipt parser, which uses the defaults. `ParseGeneric` has no fee fields. The pipeline sets `feeIncluded` only when the template says so **and** a positive `fee` was kept (`parsing_pipeline.dart:428`). The two tests (fixed bodies and every fixture body from an unknown sender → never `ParseParsed`) guard against regressions. They don't prove more than that, and they don't need to.
- **`wallet_topup` → `wallet` could give a wrong type, but no template can do that today.** No bundled template has both event `wallet_topup` and a `fee` group (checked across all institutions: only `nbe.card_purchase_fx_charged.*` and the two new included-fee templates have a `fee` group). The spec says "wallet cash-out events"; a bank's top-up fee could just as well be read as `transfer`. Also, a wallet's own `transfer_out` fee would get `transfer`, while FR-FEE-01 puts "wallet … transfer fee" under `wallet`. A later wallet template should set `feeType` explicitly. Minor (finding 2).
- **Double counting: yes, today. See M-1.**
- **Registry v13 → re-parse at app start.** This is the expected effect of a registry bump. Combined with M-1, `review` / `reparse_pending` rows that now match the included-fee template would also get a second fee row.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** (money) | `app/assets/registry/institutions/nbe.json:556`, `:575`; consumer `app/lib/features/ingestion/application/ingest_raw_messages.dart:2109` | **An included fee is counted twice.** The two new `nbe.atm_withdrawal_fee_included.*` templates ship in the bundled registry with a `fee` group. Ingestion's T-309 `_insertFee` (called from `_parsed`, `:1312`, for every `CreateTxn`, which includes `atm_withdrawal`) inserts a separate `direction = 'fee'` row whenever `r.fields.fee` is positive, and it never reads `feeIncluded`. So "ATM withdrawal EGP 1,005 incl. fee EGP 5" becomes an expense of 1,005 **plus** a fee row of 5: spend +5 twice, which breaks BR-FEE-02. The row is also keyed `fxfee|…`, the FX-fee prefix. T-390 (which fixes this) is planned for batch 108, so `main` would double count until then, and the v13 re-parse can create such rows from stored messages. Dropping `"feeIncluded": true` would not help, because the `fee` group alone triggers `_insertFee`. | Pick one: **(a)** in `_insertFee`, return early when `r.fields.feeIncluded` (one line), with an ingestion test showing that an included-fee fixture gives exactly one transaction and unchanged spend. This is a Lead-delta-size fix, and T-390 later adds the `fee_notes` write. **Or (b)** take the two `atm_withdrawal_fee_included` templates (and their 8 fixtures) out of the bundled registry until T-390 lands. In that case, keep the `feeIncluded` parser tests on an inline test registry. |
| 2 | minor | `packages/zaghlol_parsing/lib/fees/fee_type.dart:46` | `walletTopup → wallet` is the builder's own mapping (the spec says "wallet cash-out events"), and no template exercises it. A wallet's own `transfer_out` fee maps to `transfer`, while FR-FEE-01 puts wallet transfer fees under `wallet`. | Record the mapping in the as-built note of `plan-ahead.md` §3.4, and require wallet fee templates to set `feeType`. Follow-up. |
| 3 | minor | `packages/zaghlol_parsing/lib/registry/template_extractor.dart:358` (via `fee_type.dart:52`) | For a non-`fee` event with no parent mapping (e.g. a plain `card_purchase` with a `fee` group), the keyword table runs over the whole folded body, merchant name included. A merchant such as "… ADMIN …" or "WALLET …" would set the type. This residual is documented in the design note. | When such a template is added, give it a `feeType`, or run the keywords only on the text around the `fee` group. Follow-up. |
| 4 | nit | `app/test/fixtures/sms/nbe/card_purchase_fx_charged_*_fee.json` | The existing T-309 fixtures gained `feeType` / `feeIncluded` expectations. Fine, noted for traceability. | — |

---

## Checklist (batch)
- [x] `flutter analyze` clean (app, domain); parsing `dart test` green
- [x] Tests added and passing (domain 670, parsing 2334, focused app suites 1591)
- [x] RTL + LTR: no UI in this batch; copy has AR + EN for every key
- [x] No hard-coded strings (no UI)
- [x] No `double` money, explicit currency (DAOs `Money`; gold int mg)
- [x] No sensitive data in logs (new DAOs log nothing; fixtures synthetic)
- [x] Scope. T-381 also touches `snapshot_tables.dart` and the backup tests. This is justified (FR-GOAL-09, and the snapshot-tables test forces it) and documented in the task file. No drive-by refactors elsewhere.

## Notes for the Lead
- Only **M-1** needs the fix round. It belongs to lane P (T-385) but the fix site is ingestion (lane A). Option (a) is about 1 line plus a test and fits a Lead delta check.
- Follow-ups to file: T-381 #1 (`FeeType` → `FeeTypeCode`, before or within T-390), T-385 #2/#3, T-380 #1/#2 (T-058), and T-382 #3 (kind mapping, T-386).

## Lead delta check (fix round, 2026-12-03)
Fix branch `fix/batch-106` (`b08918b4`), merged into the batch. 6 files, +62 / −11.
- **M-1 (T-385), fixed.** `ingest_raw_messages.dart` `_insertFee` returns early when `r.fields.feeIncluded` (3 lines; both call sites, new and re-parse, go through it). New test `app/test/ingestion/included_fee_ingest_test.dart`: the synthetic NBE "ATM withdrawal EGP 1005.00 incl. fee EGP 5.00" message gives exactly one transaction of 100500 minor, no `fee` row. The fix agent reports the test fails with the early return removed; the Lead read the diff and ran the test on the merged batch (passes). No separate test for the re-parse path: **FU-484**, owner T-390.
- **app-ci failure on the first batch run** (`spike_guard_base_test.dart`: devSms Guard base still at registry version 12): `spike_guard_base.json` regenerated with the test's own generator; test passes on the merged batch.
- **T-381 minor #1, fixed here:** the DAO constants class is now `FeeTypeCode` (clash with `zaghlol_parsing` `FeeType`).
- Earlier Lead glue on the batch (`883f9c29`): DAO `GoalEntryKind` → `GoalEntryKindCode` (clash with the domain enum); the reviewer checked it.

**Verdict after the fix round: T-385 APPROVED.** All five tasks approved.

Follow-ups filed: FU-484…FU-489 (`docs/implementation-status.md`).
