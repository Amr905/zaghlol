# Batch review — batch 101 (T-375)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; code and security in one pass, C4 present) |
| Date | 2026-12-03 |
| Diff | `git diff origin/main...review/batch-101` (same tree as `batch/2026-12-03-101`, head `fc33d0897`) |
| Verdicts | T-375 **APPROVED** |

## Checks run

- `flutter test -x golden test/features/ingestion test/features/transactions test/features/budget`: **741 passed, 0 failed**.
- `flutter analyze lib/features/ingestion test/features/ingestion`: no issues. `dart format --set-exit-if-changed` on the same paths: clean.
- Production diff read in full (`ingest_raw_messages.dart`, `ingest_store_port.dart`, `drift_ingest_store.dart`, `currency_evidence.dart`, `ingest_records.dart`). Of the tests, only the T-375 group in `card_currency_test.dart` (fixtures, transfer-pair and exchange tests) was read. Cross-checked against `transfer_pairing.dart` (`link`, `onRemoved`, `_evaluate`), `cycle_repository.dart` (`_isExchangeSql`), `drift_transaction_repository.dart` (edit path) and the post-persist hooks.

---

## T-375 (C4): convert income and transfer legs on a card currency correction (D-101 2, FU-457)

**Verdict: APPROVED** (no blocker or major)

### Acceptance criteria

| AC | Status | Evidence |
|----|--------|----------|
| USD income on an assumed-USD card corrected to EGP → EGP estimate ≈ | Met | Test "USD income on a card assumed USD…": EGP 25,000.00, original USD 500.00, `amount_estimated = 1`, `daily`, audit with `previousAmount`. |
| USD transfer leg → converted, pair still linked or item, no row lost | Met | Test "a USD transfer leg on the card is converted…": leg converted, both legs keep `transfer_pair_id` and `is_internal = 1`, row count unchanged, kind `auto` → `cross_currency`, `previousPairKind` audited. Same-currency-again case → `manual`. |
| Categorised-only purchase converted, category kept (FU-457) | Met | `is_user_verified` no longer blocks; `restoreFx` writes only amount/FX columns. |
| User-typed amount untouched | Met (as defined by the task: `fx_rate_source = user`, plus `source` manual/voice) | `currency_evidence.dart:218`; see finding 1 for the plain amount edit. |
| No rate → item | Met | Kept in USD with open `fxRateMissing` item. |
| Negative: other leg on a different account keeps its currency | Met | `out1` unchanged in amount, currency, original and estimate flag; the other leg is never passed to `restoreFx`. |
| Negative: split / offset row not converted | Met | `locked` (offset links, split participants) checked before any conversion; negative proof recorded. |
| Integer minor units; analyze/format/tests green | Met | `convertAtRate` on `Money` minor units, `rateE9` integer; no `double` in the diff. |

### Traced properties (brief checklist)

- **Atomicity.** `_restoreRows` runs from `_maybeCorrect` inside the message's savepoint (T-372). The new `setTransferPairKind` and the now-guarded `restoreFx` both use `guardWrite` on the same database, so the leg rewrite, the pair-kind change, the audit item and the rate item commit or roll back together.
- **Other leg never changed.** The other leg's id, account, currency and time are only read (LEFT JOIN `ox`, deleted other leg reads as none) and used for `pairKindAfterRestore` and for cycle invalidation (`local.txn(otherId, …)`). No write path takes `otherId`.
- **Exchange inside the card.** `exchangeLeg` (`ingest_raw_messages.dart:1569`) = kind `fx_conversion` or other leg on the same account; returned before `locked` (`currency_evidence.dart:202`), so neither leg is converted and no item opens. Correct: converting one leg would create a same-currency "exchange" on one ledger, which `link()` refuses.
- **Pair kind and cycle totals (D-86, assumption 3).** `cycle_repository.dart` counts a leg as exchanged in/out only for a complete `fx_conversion`/`cross_currency` pair whose leg is internal. A pair is only re-kinded while complete (other leg live); both legs stay internal. So an `auto`/`manual`/`card_settlement` pair that becomes `cross_currency` moves from "internal, not counted" to "exchanged out X / exchanged in Y" — never into income or spend, so no double count; `cross_currency` → `manual` moves it back to "internal, not counted", so no transfer is dropped into income/spend either. Both legs' cycles are invalidated through `local.txn`. One-sided pairs (`in_txn_id` NULL) and pairs whose other leg is deleted are never re-kinded.
- **Hooks.** `_runHooks(inserted: false)` after a change: salary and payday hooks return early on `inserted: false`; the transfer-pairing hook skips a leg already in a complete pair, and a one-sided out leg may now find an EGP counterpart (normal pairing, acceptable).
- **Deleted rows.** `t.deleted_at IS NULL` filter kept; fee rows still excluded; nothing deleted. Test "a deleted income is never touched".
- **Integer money.** Amounts in minor units, rate in `rateE9`; no new conversion arithmetic outside `convertAtRate`.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/features/ingestion/domain/currency_evidence.dart:218`; `app/lib/features/transactions/data/drift_transaction_repository.dart:180-222` | Builder assumption 2: a plain amount edit of an SMS row with no original (e.g. the user corrected USD 31 → USD 35 on the card) leaves no mark (`_fxOf` returns null, only `is_user_verified` is set). Since FU-457 removed the `is_user_verified` block, such a row is now converted on a correction: the user's figure moves to `original`, and the shown amount becomes a daily-rate estimate. Not lost (original + `fxRestored` audit), and it matches the task's own definition (`fx_rate_source = user`), so not blocking. | FU-463: the editor stamps a "user amount" mark on any amount edit (e.g. `fx_rate_source = 'user'` or a dedicated flag), and `restorePlanOf` treats it as `userTyped`. |
| 2 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1709` (`_fxPlan`) | Builder assumption 5: after the correction, a new USD income or transfer on the now-EGP card is stored in USD (ingest converts only purchases/refunds), while the earlier ones were converted. The card's income history ends up split across EGP ≈ and USD, which is the inconsistency D-101 (2) was meant to remove. | FU-464 (PO question): extend ingest-time conversion (T-309 path) to income and transfer legs on a card whose currency differs, or confirm it stays correction-only. |
| 3 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1569-1572`; `currency_evidence.dart:218` | A cross-account exchange the user recorded ("غيّرت عملة", `recordExchange`: kind `cross_currency`, `source` manual) with a USD leg on the card is `userTyped`, so a correction opens a «ما عرفناش السعر» item on it, although both amounts were stated on purpose and the rate is implied by the pair. Safe (nothing converted), but noisy. | FU-465: treat a user-recorded exchange leg like `exchangeLeg` (keep, no item), or resolve the item by the pair's implied rate. |
| 4 | minor | `app/test/features/ingestion/application/card_currency_test.dart` (T-375 group) | No test reads cycle totals after a pair kind change; the D-86 effect (auto → `cross_currency` counted as exchanged in/out, not income/spend; `cross_currency` → `manual` not counted) is shown by reasoning only. | FU-466: one `CycleRepository.totals` assertion after the `p1` correction (exchanged in EGP / out USD, income and spend unchanged). |
| 5 | minor | `app/lib/features/transactions/presentation/detail/transaction_detail_screen.dart` | Builder assumption 6: the detail screen shows Original / Rate and the «ما عرفناش السعر» banner only for purchases/refunds; a converted or kept income/transfer leg shows ≈ but not the two fields or the banner. | FU-467 (UI lane): show the FX fields and banner for any direction with an original or an open rate item. |
| 6 | nit | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1636-1645` | An `auto` or `card_settlement` pair that becomes `cross_currency` also changes delete behaviour (`onRemoved`: the surviving leg of an exchange stays internal instead of being freed) and loses the `card_settlement` label. Accepted per assumption 3 and recorded in `previousPairKind`; noted so a later undo of `fxRestored` restores the kind too. | None now; any future "undo correction" must read `previousPairKind`. |
| 7 | nit | `app/lib/core/db/daos/review_items_dao.dart:93-95` | The `fxRestored` payload doc lists `previousAmount`, `previousOriginal`, `rateE9`, `rateSource`, not the new `previousPairKind`. | Add it when next touched. |
| 8 | nit | `docs/04-tasks/TASKS.md` (T-375 row) | Board says `TODO`; the task file says `BUILT`. | Lead updates the board in the batch PR. |

### Security / privacy (C4)

- **Data leaving the phone:** none added; no network, no analytics.
- **Logging:** no `print`/`log`/`debugPrint` in the changed files; audit payloads carry amounts and currency codes only (same as T-372), stored locally in the encrypted DB.
- **SQL:** all new SQL uses bound variables (`?1`, `?2`, `Variable.withString`); `$_maxRestoreRows` is a compile-time constant. `setTransferPairKind` takes a kind string only from `RestorePairKind` constants; the schema `CHECK` on `transfer_pairs.kind` backs it.
- **Data integrity:** nothing deleted; the other leg is never written; writes wrapped in `guardWrite` inside the message savepoint; deleted rows excluded by the query.
- **Fixtures:** synthetic only (`ZBANK`, card `*5555`, round amounts); no real SMS.
- **Encryption / keys:** untouched.

No security findings.

---

## Follow-ups

| ID | From | Owner | Summary |
|----|------|-------|---------|
| FU-463 | T-375 #1 | flutter-core-engineer | Editor marks a plain amount edit as user-typed; correction then keeps it with an item |
| FU-464 | T-375 #2 | PO → flutter-core-engineer | Ingest-time conversion of income/transfer legs on a card in another currency (or confirm correction-only) |
| FU-465 | T-375 #3 | flutter-core-engineer | User-recorded cross-account exchange leg: no «ما عرفناش السعر» item on correction |
| FU-466 | T-375 #4 | flutter-core-engineer | Cycle-totals test after a pair kind change (D-86) |
| FU-467 | T-375 #5 | flutter-ui-engineer | Detail screen FX fields and rate banner for income/transfer legs |

## Notes for the Lead

- No fix round needed. Nits 7 and 8 can be done in the batch PR.
- FU-464 is a product question (assumption 5); worth asking the PO together with D-101 follow-ups, since it decides whether the card's income history stays in one currency after a correction.
