# Batch review — batch 103 (T-377)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; code and security in one pass, C4 present) |
| Date | 2026-12-03 |
| Diff | `git diff origin/main...review/batch-103` (same tree as `batch/2026-12-03-103`, head `7eeffa609`) |
| Verdicts | T-377 **APPROVED** |

## Checks run

- `flutter test -x golden test/features/ingestion test/features/transactions test/features/budget test/features/salary test/features/transfers`: **899 passed, 0 failed**.
- `packages/zaghlol_domain`: `dart test`: **622 passed, 0 failed**.
- `dart format --set-exit-if-changed` on every changed Dart file: clean. `flutter analyze` on `lib/features/{ingestion,salary,transactions}`, `card_currency_test.dart` and `test/features/salary`: no issues.
- Production diff read in full: `transfer_matching.dart` (`exactOriginalCandidates`, `decideExactOriginal`), `transfer_pairing.dart` (`_evaluate` new step, `_freeLegs`/`_rowOf` columns), `salary_rules.dart` (`SalaryCandidate.amountIn`, `salaryMatches`), `salary_matching.dart`, `salary_service.dart` (`_findReceived`), `ingest_raw_messages.dart` (`_foreignTwin.confirms`/`sameParty`, `_reconcile` FU-471 branch), `drift_ingest_store.dart` (`transferPairOf`). Read around them: `_unlinkedFrom`, `_dismissedFx`, `_writePair`/`_claim`, `decideSameCurrency`, `pairKindAfterRestore`, `cycle_repository.dart` `_isExchangeSql`, `decideSalaryCandidate`, the two `SalaryFoundExisting` callers. Tests: only the T-377 group in `card_currency_test.dart` skimmed (fixtures).

---

## T-377 (C4): exact-original auto pair, salary on the original, safer FU-417 merge, unpaired kept legs (FU-468…FU-471)

**Verdict: APPROVED** (no blocker or major)

### Acceptance criteria

| AC | Status | Evidence |
|----|--------|----------|
| Exact original-amount match → `cross_currency` auto pair, no suggestion | Met | `_evaluate` step after same-currency/multi-currency, before suggestions (`transfer_pairing.dart:592-617`); `_writePair` + `_claim` (both legs `is_internal = 1`), open items resolved `paired`. Test "FU-468: a converted leg…" (both orders, real hook); negative proof 1. |
| Off by one minor unit → suggestion only | Met | `Money ==` on currency + minor (`transfer_matching.dart:152`); test "FU-468 negative…"; domain tests incl. two candidates either side. |
| USD salary plan matches converted EGP ≈ credit; manual not counted twice | Met | `SalaryCandidate.amountIn` (stored, else original, never converted); `salaryMatches` uses it for both plan and manual merge (`decideSalaryCandidate`), `_findReceived` SQL widened to `original_currency = ?1` and loose path uses `amountIn`. Salary tests in both arrival orders. |
| Different references not merged | Met | `sameParty` in `confirms` (`ingest_raw_messages.dart:1845-1862`); only the FU-417 confirmation path, copies/settles unchanged; negative proof 2. |
| Unpaired kept leg switched once, ≤ 1 item | Met | `_reconcile` guard now only for `fx_conversion` or same-account pairs (`:1997-2007`); unpaired → patch + `fxRateMissing` item resolved by bank, no `settledAmountDiffers`. Paired → `setTransferPairKind` via `pairKindAfterRestore`, other leg only announced (`local.txn`), never written; negative proof 3. |
| D-85 reworded | Met | `requirements.md` D-85 row cites D-101 (2), T-376/T-377. |
| Integer minor units; analyze/format/tests green | Met | No `double`; `salaryAmountClose` BigInt; nothing converted in the new code. |

### Traced properties

- **Wrong auto-pairs.** Requires: both legs `sms`/`notification`, opposite direction, different ledger (`_ledgerIds`, T-266), different stored currency, ≤ 5 min, original == other's stored amount exactly, unique both ways. Unlinked legs are skipped through the shared `_freeLegs(skip: unlinked)` pool; dismissed `fx_pair_suggestion` pairs are filtered with `_dismissedFx` (txn_id or payload, so both directions). Already-paired legs are excluded by `_freeLegs` (only free or one-sided out). Reverse check sees only self's 5-minute pool, the same as `decideSameCurrency` (not new). See finding 1 for the source filter applied before the uniqueness count.
- **Cycle totals after re-kind.** `_isExchangeSql` counts complete `cross_currency` pairs as exchanged in/out while internal; both auto-paired legs are internal via `_claim`. FU-471 re-kind keeps `is_internal` (pair legs already internal) and announces both legs' cycles, so cached cycles are invalidated. A `card_settlement` pair would become `cross_currency` — finding 2.
- **The other leg never written.** `_reconcile` touches only `target` (`updateTxn`) and the pair row's `kind`; the other leg is only passed to `local.txn` for the change event. `transferPairOf` LEFT JOINs a live other leg; a deleted or missing one yields no re-kind (`pairKindAfterRestore` returns null on `other == null`).
- **Salary.** A hand-entered USD salary merges into the converted EGP ≈ credit (manual soft-deleted, one live row); the reverse order is caught by `_findReceived`. No path compares a USD plan with an EGP credit lacking a USD original (negative test). `SalaryFoundExisting.amount` stays the stored EGP ≈ amount (finding 3).
- **FU-470.** `_matchKey` normalises both sides the same way; counterparty compared only for the same kind; a missing value on either side never rejects.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/features/transactions/application/transfer_pairing.dart:597-602` | The pool is filtered to `sms`/`notification` legs **before** `decideExactOriginal` counts candidates. A manual, pasted or imported opposite leg that matches equally well within 5 minutes is invisible, so the message leg pairs "uniquely" despite a second candidate. The header promises "nothing is paired on doubt". Narrow (needs a second exact-equal opposite leg in another currency within 5 minutes). Filtering dismissed legs first is fine (same as unlinked). | Count candidates over the pool minus dismissed (all sources), require exactly one both ways, then require both legs to be message sources; otherwise fall through to the suggestion. Add a test with a manual equal leg. |
| 2 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:2023-2031`; `app/lib/features/ingestion/domain/currency_evidence.dart:238-249` | FU-471 now reaches `pairKindAfterRestore` from ingest. A kept leg in a `card_settlement` pair (USD paid into an EGP credit card, no rate known) is re-kinded `cross_currency`, so the card payment counts as "exchanged in" EGP / "exchanged out" USD in the cycle rather than a settlement. Same rule T-375 already applies on card correction; rare (needs an empty rate table). | Decide (PO/Lead) whether a `card_settlement` pair keeps its kind when its legs end in two currencies; if so, return null for it in `pairKindAfterRestore` and test it. |
| 3 | minor | `app/lib/features/salary/application/salary_service.dart:368`; `app/lib/features/salary/presentation/expected_salary_row.dart:52`; `app/lib/features/transactions/presentation/edit/transaction_edit_screen.dart:443` | When a USD salary entry or USD plan finds the converted credit, the "is this the same one?" dialog shows the stored EGP ≈ amount through `format.money` with no ≈ mark and no USD original. The user typed USD and sees an unexplained EGP figure; D-29 wants converted amounts labelled. | Pass the original (or an `approximate` flag) on `SalaryFoundExisting` and show the USD original, or the EGP amount with ≈, in `askSalarySame`; widget test in ar/en. |
| 4 | nit | `docs/04-tasks/TASKS.md` | T-377 row status should match the task file once merged. | Lead updates the board in the batch PR. |

### Security / privacy (C4)

- **Data leaving the phone:** none added; no network, analytics or new platform channel.
- **Logging:** no new `print`/log/diag; no exception text carries amounts, references or counterparties. Review payloads unchanged in shape.
- **Fixtures:** synthetic only (`ZBANK: Sent/Received USD … card *1234 [ref …]`, synthetic test accounts).
- **Encryption / storage:** no schema change, no new file, preference or cache. New SQL (`transferPairOf`, widened `_findReceived`, `_freeLegs` columns) is parameterised; `_dismissedFx` `LIKE` uses an internal id.
- **Money:** integer minor units throughout; nothing converted by the new code; `Money ==` for the exact match; `salaryAmountClose` BigInt.
- **Integrity:** no row deleted except the existing salary manual merge (conditional soft delete); the other transfer leg is never written; the FU-417 merge is narrower than before.

No security findings.

### Follow-ups

| FU | Severity | Owner | Summary |
|----|----------|-------|---------|
| FU-472 | minor | core lane | Exact-original auto pair: count candidates across all sources before requiring message sources (finding 1). |
| FU-473 | minor | core lane (PO/Lead to decide) | `card_settlement` pair re-kinded `cross_currency` when a kept leg is switched (finding 2). |
| FU-474 | minor | UI lane | Salary "same one?" dialog shows EGP ≈ without ≈ / original for a USD entry (finding 3). |
