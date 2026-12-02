# Batch review — batch 100 (T-372, T-373, T-374)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; code and security in one pass, C4 present) |
| Date | 2026-12-02 |
| Diff | `git diff origin/main...review/batch-100` (same tree as `batch/2026-12-02-100`, head `da799cf7a`) |
| Verdicts | T-372 **CHANGES_REQUESTED** · T-373 **APPROVED** · T-374 **APPROVED** |

## Checks run

- `flutter test -x golden test/features/ingestion test/features/budget test/features/accounts test/core/catalog test/core/settings`: **744 passed, 0 failed**.
- `flutter analyze`: no issues. `dart format --set-exit-if-changed lib test`: clean.
- Production diff read in full. Of the tests, only the riskiest were read (fixtures in `card_currency_test.dart`, `excluded_accounts_test.dart` setup).

---

## T-372 (C4): card currency from evidence, correction, FU-417 merge

**Verdict: CHANGES_REQUESTED** (1 major)

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| USD-only then EGP balance → EGP card, USD row an estimate | PASS | `card_currency_test.dart` "USD-only first, then an EGP balance SMS…", cross-run correction test |
| Credit card with EGP limit → EGP | PASS | "a credit card whose limit is in EGP…" |
| USD-only with USD-limit card → USD | PASS | "USD-only purchase with a USD-limit message…", "assumed EGP … then a USD-limit message" |
| No evidence → home | PASS | "another card's balance is no evidence; no evidence: the bank's home currency…" |
| User-set currency never changed | PASS | "a currency the user set is never changed", "a card the user made…"; `facts.userOwned` guard in `_maybeCorrect` |
| Estimate + billed → one row, bank amount, category kept | PASS | "estimate (category set by the user) + billed SMS…", `fx_purchase_test.dart` updated |
| Kept no-rate row + billed → one row | PASS | "a kept no-rate row + the billed SMS: one row" |
| Second copy of the billed SMS adds nothing | PASS | same-text and notification-copy test (`nearCopy` via `copyRxMs`) |
| Negative: two same-amount purchases not merged; other card's billed SMS not merged | PASS | both negative tests; `confirms` needs exactly one candidate and exact last-4 |
| User's edits (category, note, **splits**) kept | **FAIL (partial)** | splits not guarded on the merge path, see #1 |
| Integer minor units; analyze/format/tests | PASS | `convertAtRate` / `impliedRateE9` on `Money`; no `double` |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | **major** | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1908` (`_reconcile`) | The merge path guards offset links but not **split participants**. `split_participants.share_minor` is in the expense's currency (`transfers_dao.dart:87`). (a) For a **kept** row (USD kept on an EGP card) with splits, `replace` changes the row to EGP and leaves the shares as they are, so a share of USD 15.50 now reads as EGP 15.50. That is a silent currency change of user-typed money (CLAUDE.md §2.4). (b) For an estimate, a bank amount below Σ shares breaks the FR-XFR-04 rule that shares never exceed the expense (`reimbursements.dart` `_checkShares`). T-372 makes this reachable for user-verified rows and promises "splits kept". The restore path already locks split rows (`restoreCandidates` `locked`); the merge path should do the same. Case (a) already existed for unverified kept rows (FU-416). | Add a store query for Σ `share_minor` of the row (or count of participants). When the row has participants and (`kept` or Σ shares > `billed.minor`), set `replace = false` so the existing `settledAmountDiffers` item is raised. Add one test: a kept row with a split + billed SMS keeps its currency and amount and gets the item. |
| 2 | minor | `ingest_raw_messages.dart:1458` (`_runEvidence`) | Run evidence is read from every parsed message of the card in the batch, including messages that are later dropped (ignore rules, stage-0 drop, duplicates). A dropped balance SMS can still decide a new card's currency. Low impact, because it is still the bank's own statement about the same card. | Follow-up FU-455: read evidence only from messages that pass the Guard and ignore rules, or document why it doesn't matter. |
| 3 | minor | `ingest_raw_messages.dart:1786` (`confirms`) | When there are two estimates of the same USD amount, merchant and card within 7 days, both billed SMS fall back to `possibleDuplicate` and are inserted as new rows. That gives 4 rows until the user reviews them. The rows are flagged, not silent. | FU-456: after the first billed SMS, consider matching the oldest unconfirmed estimate (FIFO), or accept and document. |
| 4 | minor | `currency_evidence.dart` `restorePlanOf` (last branch) | When an account assumed USD is corrected to EGP, its plain USD purchases are converted. A purchase the user categorised (`is_user_verified`) is not converted and only gets an item, even though the user never typed its amount. The user ends up with a review item for each categorised purchase. Safe, but noisy. | FU-457: tell "amount typed by the user" apart from "verified by a category edit", if such a flag becomes available. |
| 5 | nit | `drift_ingest_store.dart` `restoreFx` | Unlike the other new writes, it is not wrapped in `guardWrite`. `_txns.updateById` likely guards on its own, so this is only an inconsistency. | Fix in passing if touched. |

### Security / privacy (C4)

- **Atomicity:** the correction (account currency, flag, audit item, every re-stored row, items) runs inside the message's savepoint within the batch's single `BEGIN IMMEDIATE` transaction. The assumed-currency setting is read and written on the same DB inside that transaction, so a rollback leaves the account, its rows and the flag consistent. PASS.
- **User data never overwritten:** the user-set currency (`account_review_done`, credit limit, linked, merged) is never corrected (negative proof 1). Rows with source `user`/`bank`, offset-linked rows, rows in transfer pairs and rows with splits are skipped by the restore. Deleted rows are never changed, on both the restore path (`deleted_at IS NULL`) and the merge path (test). Every re-stored row keeps an `fxRestored` audit item holding its previous values. **Gap:** splits on the merge path, finding #1.
- **No silent conversion:** a correction with no rate keeps the row in its own currency and opens an `fxRateMissing` item (negative proof 3). A rate older than 72 h is not used (T-309 rule).
- **Settings codec:** bounded (300 entries, ids ≤ 64 characters, `^[A-Z]{3}$`). Undecodable text reads as empty, which means "never correct", the safe side. Ids are escaped.
- **Logging and fixtures:** nothing new logs or prints. Review payloads hold ids, codes and typed amounts only, as existing practice allows. Test SMS are synthetic (`ZBANK`, `*5555`). PASS.
- **No backend or network calls added.** PASS.

---

## T-373 (C3): «ده مش بتاعي» excludes the account from totals

**Verdict: APPROVED**

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Totals, a budget and a chart query exclude hidden rows and include them again after Undo | PASS | `excluded_accounts_test.dart` "totals and a budget exclude…", "a chart query excludes…" |
| Transfer to/from a hidden account counts as expense/income | PASS | two transfer tests; `isInternalSql` / `isExternalSql` / `_isExchangeSql` all check the partner leg |
| Cache follows hide/undo | PASS | "the watcher drops the cache only when the hidden set changes" |
| Message + banner ar/en, no hard-coded strings | PASS | `account_review_screen_test.dart`, `card_detail_test.dart` (both locales); ARB keys added in both files, Egyptian colloquial |
| Goldens via app-regen only | PASS | no golden files in the diff |

SQL checked: `accountCountsSql` is applied in `CycleRepository.loadRows` (rows and offset `active`), in `ChartRepository._base` (so it covers every chart, inflation and cash-pool query), in the `_linked` / `_netIncome` offset netting, in `firstDataDay` and the currency chips, in the cash-cover CTE and in the three salary/payday queries. Where `_isExchangeSql` sits after `AND NOT`, operator precedence is correct. The `is_internal` alias in SELECT does not shadow the WHERE fragment, because the fragment reads the qualified `transactions.is_internal`. No double counting found: when both legs are on hidden accounts, both are dropped by `accountCountsSql`.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 6 | minor | `app/lib/features/salary/application/salary_service.dart:312`, `salary_matching.dart:102`/`:252` | Salary detection still requires `is_internal = 0`, so a `transfer_in` from a hidden ("not mine") account is not seen as possible salary, unlike the totals (scope 2). | FU-458: use `isExternalSql` in the salary/payday queries. |
| 7 | minor | `app/lib/features/insights/data/chart_repository.dart:122` (`_base`) | A hidden account's own detail screen (charts filtered to that account) now shows empty charts, because `_base` drops its rows. The banner explains this, but the account's own history looks empty. | FU-459: skip `accountCountsSql` when the filter names only hidden accounts, or show "not counted" in place of an empty chart. |
| 8 | minor | scope ("recurring detection", mascot rules) | Recurring detection (`recurring_repository.dart`) still reads hidden accounts (builder assumption 3). A "not mine" card's subscriptions can still show as the user's bills. | FU-460: PO/Lead to confirm, or filter recurring candidates by `accountCountsSql`. |
| 9 | nit | `excluded_accounts_watcher.dart:33` | A hide that lands between the initial read and the `tableUpdates` subscription is missed until the next accounts change. Very unlikely at app start. | Subscribe first, then read. |

D-69 being superseded is a PO item (Lead to record), not a finding.

---

## T-374 (C2): "Bank fees" system category

**Verdict: APPROVED**

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Seed includes `fees`; upgrade moves uncategorised fee rows; user-categorised untouched | PASS | `catalog_seed_loader_test.dart` (new cases), `asset_source_test.dart`, `catalog_build_test.dart` |
| ar + en names, glyph | PASS | catalog data (`رسوم ومصاريف بنكية` / `Bank fees`), `category_glyph.dart` 🏦 + test |
| Backend kept in step | PASS | `tools/catalog_build/data/catalog_seed.csv` is the bundled backend seed (`BundledSeedCsvTests`) |
| analyze / tests | PASS | see Checks run |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 10 | minor | `app/lib/core/catalog/catalog_seed_loader.dart:122` | The one-time move uses `customStatement`, which sends no Drift table-update notice and does not drop cycle caches. Open streams and cached per-category cycle totals keep fee rows as "uncategorised" until the next change. It runs at startup, so the impact is small. | FU-461: use `customUpdate(..., updates: {transactions})` and invalidate the cycle summaries (or bump the data version). |
| 11 | minor | `tools/catalog_build/data/catalog_curated.csv` (keyword `fees` en, `رسوم` ar) | Bare "fees" / «رسوم» tie at weight 60 with education's "school" for text like "school fees" / «رسوم دراسية». The merchant alias usually wins, but keyword-only text is ambiguous. | FU-462: use more specific phrases or a lower weight for the bare words. |

---

## Follow-ups

| FU | Task | Owner | Summary |
|----|------|-------|---------|
| FU-455 | T-372 | flutter-core-engineer | Run evidence only from messages that pass the Guard and ignore rules |
| FU-456 | T-372 | flutter-core-engineer | Two identical estimates + two billed SMS: FIFO confirmation instead of 4 flagged rows |
| FU-457 | T-372 | flutter-core-engineer | Category-verified purchases not converted on correction (only an item) |
| FU-458 | T-373 | flutter-core-engineer | Salary/payday queries: transfer from a hidden account counts as income |
| FU-459 | T-373 | flutter-ui-engineer | Hidden account's own detail charts are empty |
| FU-460 | T-373 | Lead / PO | Recurring detection still reads hidden accounts |
| FU-461 | T-374 | flutter-core-engineer | Fee-row move: notify table updates and invalidate the cycle cache |
| FU-462 | T-374 | catalog | `fees` / «رسوم» keyword ties with education ("school fees") |

## Notes for the Lead

- One fix brief for the T-372 lane: finding #1 only (about 20 lines + 1 test). This is a small fix, so a Lead delta check is enough.
- T-373's D-69 supersession needs the PO's confirmation (builder assumption 1).

## Lead delta check (T-372 major)
Fix `2448eb5ab`: `_reconcile` now also reads `splitSharesMinor(target.id)` and keeps the row (raising `settledAmountDiffers`) when it has participants and is a kept row or the shares exceed the billed amount — same rule as the offset-link guard. 10 production lines. New test "kept USD row with a split + billed SMS keeps its currency and amount and gets the item" fails without the guard (verified by the fix agent) and passes; the estimate-with-small-split case still merges. `flutter test -x golden test/features/ingestion`: 318 passed. **T-372: APPROVED.**
