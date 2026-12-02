# Batch review — batch 102 (T-376)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; code and security in one pass, C4 present) |
| Date | 2026-12-03 |
| Diff | `git diff origin/main...review/batch-102` (same tree as `batch/2026-12-03-102`, head `99fe0646d`) |
| Verdicts | T-376 **APPROVED** |

## Checks run

- `flutter test -x golden test/features/ingestion test/features/transactions test/features/budget test/features/salary test/features/transfers`: **892 passed, 0 failed**.
- `flutter analyze lib/features/ingestion` plus the two changed test files: no issues. `dart format --set-exit-if-changed` on the changed files: clean.
- Production diff read in full (`ingest_raw_messages.dart`: `_fxStoredDirections`, `_foreignAmountOf`, `_fxPlan`, `_restoreRows` FU-465 clause, `_reconcile` guard), with `_parsed`, `_foreignTwin` and `_newAccountCurrency` read around it. Cross-checked against `transfer_pairing.dart` (`_evaluate`: same-currency → multi-currency → cross-currency suggestion), `salary_matching.dart` and `zaghlol_domain/salary/salary_rules.dart` (same-currency rule). Of the tests, only the transfer-leg, kept-leg and merge tests in `card_currency_test.dart` and the new salary test were read.

---

## T-376 (C4): convert foreign income and transfer legs at ingest (D-101 2, FU-464, FU-465)

**Verdict: APPROVED** (no blocker or major)

### Acceptance criteria

| AC | Status | Evidence |
|----|--------|----------|
| USD income on an EGP card → EGP ≈ with USD original | Met | `_fxPlan` now plans `income`/`transfer_in`/`transfer_out` (`ingest_raw_messages.dart:1386`, `:1738`); test "USD income (transfer in and salary)…"; negative proof 1 recorded. |
| Stated EGP credited amount → exact | Met | `_fxPlan` same-currency branch: original kept, `bank` source with implied rate. |
| No rate → kept + item | Met | `rateMissing` → `fxRateMissing` review item (`:1323`). |
| USD transfer leg → converted, pairs as `cross_currency`, other leg unchanged | Met | Test uses the real `TransferPairingHook`: `fxPairSuggestion` opened on the converted leg naming `in1`; `link()` gives `crossCurrency`; `in1` unchanged. |
| USD income into a USD account → unchanged | Met | Same-currency branch returns `plain` (no original). |
| Negative: EGP income on a USD card not converted | Met | `home != null && amount.currency == home` → `plain` (`:1753`). |
| Negative: user-entered income never converted | Met | Manual/voice rows go through `DriftTransactionRepository.add`, never `_fxPlan`; test covers it. |
| Scope 3: FU-417 merge for income | Met | `_foreignAmountOf` widened; estimate + credited message → one row; kept transfer leg guarded (negative proof 2). |
| Scope 4: salary reads converted amount | Met (payday) | New salary test: EGP ≈ row, payday auto set. See finding 2 for plan/manual matching. |
| Scope 5: FU-465 | Met | `_restoreRows` clause (`:1590`): complete `cross_currency` pair + `userTyped` → `exchangeLeg` (keep, no item); negative proof 3. |
| Integer minor units; analyze/format/tests green | Met | `convertAtRate` on minor units, `rateE9` integer; no `double` in the diff. |

### Traced properties

- **Transfer pairing, no lost transfer, no double count in one currency.** A converted EGP ≈ out leg against a USD in leg is no longer equal-currency, so `decideSameCurrency` does not match; the leg reaches the cross-currency step and an `fxPairSuggestion` is opened (with `anyWhenNoRate: true`, so also without a rate). Arriving in either order works (the later leg's evaluation sees the earlier free leg). Nothing is dropped; the transfer is offered instead of silently paired (assumption 2). Until the user confirms, the out leg counts as EGP spend and the in leg as USD income — see finding 1.
- **Kept transfer leg.** A leg kept in USD (no rate) keeps the message currency, so its pairing is exactly as before T-376 (same-currency auto pair with a USD leg still works). The `_reconcile` guard (`:1974`) prevents a currency change under a possible same-currency pair. Estimate legs (already EGP) take the bank's EGP amount with no currency change, so the pair kind stays valid.
- **New accounts.** `_newAccountCurrency` and `isForeignOnly` still use `_fxDirections` (purchases/refunds) only, so an account first seen through a USD income is created in USD and nothing is converted for it (assumption 1). Correct and conservative.
- **Merge window (assumption 4).** `confirms` needs a billed message (original = stored foreign amount, amount in the account currency), same source, same card exactly, both posted, estimate ≤ 7 days older; two candidates → `possibleDuplicate`, never merged. The residual risk (two distinct same-amount USD credits, the first an estimate, the second already stating EGP) is finding 3.
- **Exchange legs on correction (FU-465).** Requires `pair.otherId != null` (complete pair) and `userTyped` (manual/voice), so an SMS leg in a confirmed cross-currency pair still converts per T-375. Correct.
- **Hooks.** A merge runs hooks with `inserted: false`; salary/payday return early, so a merged estimate keeps its salary tie.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1738`; `app/lib/features/transactions/application/transfer_pairing.dart:580-607` | Assumption 2: a USD transfer-out on an EGP card and the USD transfer-in on the user's USD account used to auto-pair silently (same currency). Now the converted out leg is only a suggestion; until the user taps it, the EGP ≈ leg counts as spending and the USD leg as income. Not a double count in one currency and nothing is lost, and it follows the "cross-currency = suggestion" rule (D-86), but an exact match on the stored original (leg's `original` currency and minor equal to the other leg's amount, same window) is as strong evidence as the old same-currency match. | FU-468: in `_evaluate`, auto-pair as `cross_currency` when the converted leg's original equals the other leg's amount exactly and it is the only such candidate; keep the suggestion otherwise. PO/Lead to confirm since it relaxes D-86. |
| 2 | minor | `packages/zaghlol_domain/lib/salary/salary_rules.dart:141,190`; `app/lib/features/salary/application/salary_matching.dart:172` | Salary matching requires the credit's currency to equal the plan's / manual salary's. A user whose plan (or hand-entered salary) is in USD and whose bank states only USD on the EGP account used to match; now the credit is EGP ≈ and no longer ties. A hand-entered USD salary then stays live beside the captured EGP ≈ credit (counted twice across currencies). The opposite case (EGP plan) now matches better. No test covers either. Also D-85 still says "stored in its own currency". | FU-469: salary matching also compares a credit's `original_amount`/`original_currency` against a plan or manual entry in that currency; Lead to update D-85 text to cite D-101 (2) (≈, original kept). |
| 3 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1842-1855` | Assumption 4: income/transfer messages rarely carry a merchant, so `sameCard` reduces to last-4. A second, different USD credit of the same amount on the same card within 7 days that already states EGP would be folded into an earlier estimate (row count drops by one). Narrow (needs a format change between two messages from the same sender), and two candidates already go to review. `TxnCandidate` carries `referenceNo` and counterparty fields that could rule out a mismatch cheaply. | FU-470: in `confirms`, reject a candidate whose `referenceNo` (or counterparty value) is set on both sides and differs. |
| 4 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1974-1979` | The kept-transfer-leg guard applies whether or not the leg is in a pair; an unpaired kept leg is never switched to EGP by the bank's credited message, keeps its open «ما عرفناش السعر» item and gains a `settledAmountDiffers` item (two items for one answer). Safe, noisy. Builder flagged it. | FU-471: apply the guard only when the leg is in a pair; for a paired leg switch it and re-kind the pair with `pairKindAfterRestore` (as T-375 does). |
| 5 | nit | `docs/04-tasks/TASKS.md` (T-376 row) | Board says `TODO`; task file says `BUILT`. | Lead updates the board in the batch PR. |

### Security / privacy (C4)

- **Data leaving the phone:** none added; no network, analytics or new channel. `dailyRateE9` reads the local `fx_rates` table only.
- **Logging:** no new log, diag or exception text; review payloads carry amounts and currency codes only (same shape as T-309/T-375), no message body.
- **Fixtures:** synthetic only (`ZBANK: Received/Sent USD …` bodies; the salary test reuses the existing synthetic `arab_bank` body).
- **Encryption / storage:** no schema change, no new file, preference or cache.
- **Money:** integer minor units throughout; conversion only through `convertAtRate`; every converted row is marked ≈ with its original and rate source (never silent); user-entered rows never pass through ingest conversion.
- **Integrity:** no row is deleted; merges keep the raw message attached; the only currency change on an existing row (kept → bank amount) is blocked for transfer legs.

No security findings.

### Follow-ups

| FU | Severity | Owner | Summary |
|----|----------|-------|---------|
| FU-468 | minor | core lane (PO/Lead to confirm) | Auto-pair a converted leg as `cross_currency` when its original exactly equals the other leg's amount. |
| FU-469 | minor | core lane + Lead (SRS D-85) | Salary matching against the credit's original currency; reword D-85. |
| FU-470 | minor | core lane | `confirms` rejects a differing reference/counterparty for merchantless credits. |
| FU-471 | minor | core lane | Kept-transfer-leg guard only for paired legs; re-kind the pair instead. |
