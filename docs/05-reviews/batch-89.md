# Batch 89 review (`batch/2026-11-30-89`): T-309 (C4), T-310 (C3), T-311 (C3)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers code and security, PO 2026-11-13) |
| Date | 2026-11-30 |
| Diff | `git diff origin/main...613c1dd2f` (production diff read in full for `app/lib`, `packages/*/lib`, registry and guard assets; tests run, only the riskiest read) |
| Verdicts | T-309 **CHANGES_REQUESTED** (1 major) · T-310 **APPROVED** · T-311 **APPROVED** (minors) |

## Checks run on the merged tree

| Check | Result |
|---|---|
| `flutter pub get --enforce-lockfile` + `flutter analyze` (app) | clean, no issues |
| `flutter test -x golden test/features/accounts test/features/money test/features/transactions test/features/ingestion test/core test/features/export_import test/features/home test/features/onboarding test/app` | **2780 passed, 1 skipped, 0 failed** |
| `dart test` packages/zaghlol_domain | 610 passed |
| `dart test` packages/zaghlol_parsing | 2077 passed |
| `dart run registry_lint --registry … --fixtures … --check-guard-config …` | 64 institutions, 1427/1427 fixtures pass, 0 findings; `dart test` in tools/registry_lint 8 passed |
| Scenario probes (scratch test, deleted after the run, not committed) | see M1 and m1–m2 below; the inputs are written into the findings |

Not run here: goldens (CI `app-regen`), db-platform device jobs (`ci/T-309` / batch run), Android APK/lint.

---

## T-309 (C4): foreign purchase stored in the account currency, schema v8, reconcile, fee, corrections, ≈ UI

**Verdict: CHANGES_REQUESTED** (M1).

### AC → test map

| AC | Result | Evidence |
|---|---|---|
| Both message shapes on an EGP card, USD card, missing rate, fee | PASS | `fx_purchase_test.dart` groups "ingest on an EGP card", "fee"; NBE fixtures `card_purchase_fx_charged_{en,ar}_fee.json` (registry_lint green) |
| Reconcile once, flag cleared; two purchases never merged | PASS | `fx_purchase_test.dart` group "reconcile" (copy, reverse order, pending → posted, two estimates, other shop, user-verified) |
| Migration v7→v8 (+ db-platform), old backup restores | PASS locally; db-platform unverified | `migration_v8_test.dart` (frozen step vs dumps, opener path, rows kept, failing step restores v7 file); `backup_restore_test.dart` "T-309: a backup made before v8 (schema v7)…" |
| ≤ 3 negative proofs | PASS | `noSilentForeignOnEgp()` (1), UI ≈ tests (2), "negative proof 3" (3) |
| Widget tests ar/en row + detail; goldens | PASS (widget); goldens via app-regen | `fx_purchase_ui_test.dart`, `fx_purchase_golden_test.dart` |
| Export/import columns | PASS | `export_test.dart`, `import_csv_test.dart` "T-309 FX columns" |
| User correction | PASS | `fx_correction_test.dart`, UI tests (Arabic digits) |

### What I checked and found correct
- **Math** (`fx_billing.dart`): BigInt only, `orig × rate × 10^exp(acct) / (10^exp(orig) × 1e9)`, half away from zero (positive inputs, so half-up), result range-checked, zero → null. Exponents come from `Currency` (JPY 0 / KWD 3 handled by the formula). `parseRateE9` bounds: 9 integer digits × 1e9 < 2^63, then capped at `maxFxRateE9`. No `double` anywhere in the diff (the only `double` hit is the generated `parse_confidence` column).
- **Rate direction**: `dailyRateE9(base: purchase currency, quote: account currency)`; direct row preferred (`ORDER BY (base = ?2)`), else `inverseRateE9` of the reverse row. `fx_rates` has PK `(base, quote)`, so at most one row per direction; no ordering by `as_of` needed.
- **No foreign amount silently on an EGP account** (for templated expense/refund): shape (b) converts or flags `fxRateMissing`; the detail screen also recomputes `rateMissing` from the live account currency, so even legacy rows show the banner.
- **Reconcile matching** cannot hit another purchase for "same amount, two merchants, ±2 min, same card": `merchantCompatible` rejects different merchants, cross-channel requires a different source, and ambiguity (more than one match) falls through to the normal dedupe with `possibleDuplicate`; T-286 `hasCrossChannelCopy` guard reused. Exact (bank/user) and user-verified rows are never overwritten (`replace` requires `amountEstimated && !isUserVerified`); a differing bank amount on an exact row goes to `settledAmountDiffers`.
- **Migration safety**: additive `ALTER TABLE … ADD COLUMN` with the rate column first; the `amount_estimated` CHECK evaluates to true for every existing row (`DEFAULT 0`), `fx_rate_*` NULL pass their CHECKs, so the step can't fail on real data. Frozen statements are checked against the v7/v8 dumps; the opener restores the v7 file on failure.
- **Backups**: v7 snapshot restores with defaults (test); a v8 snapshot on a v7 app is refused by the existing `BACKUP_SNAPSHOT_NEWER_SCHEMA` path (`snapshot_db.dart:233`).
- **Export/import**: 3 columns appended (20), the 14/16/17 headers still accepted; rate exported lossless (9 decimals), imported through `_digits` + `parseRateE9`; an estimate is only imported with an original in another currency and a rate (the table CHECK holds).
- **Registry v12**: both NBE `fx_charged` patterns only gain one optional `(?: … fee …)?` group before the existing tail; the rest of the regex is byte-identical. 1427 fixtures pass.

### Security / privacy part
| # | Rating | Item |
|---|---|---|
| S1 | Info | No logging, `print` or diagnostics of bodies, amounts or labels added. Review payloads hold only the account currency (`fxRateMissing`) and the old estimate/rate/source (`fxEstimateConfirmed`), in the encrypted DB; no raw SMS. New fixtures are synthetic (`synthetic-unverified`). |
| S2 | Info | No network calls added; the daily rate is read from the local `fx_rates` table (already fed by the price feed, BR-SYNC-03 unchanged). |
| S3 | Info | `rateTextOf` returns `****` when amounts are hidden, so the rate does not leak a hidden amount. |

No security finding needs a fix before merge.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|---|---|---|---|
| M1 | **major** | `app/lib/features/ingestion/application/ingest_raw_messages.dart:1380-1397` (`_fxPlan`), with builder assumption 3 | A **home-currency (EGP) purchase on a card stored in USD is converted into a USD estimate**, and that estimate can never be confirmed. Concrete input (zbank, home EGP, rate USD→EGP 50.00 stored): (1) first message ever for the card `Purchase USD 31.00 at netflix card *5555` creates the card **in USD** (T-309 assumption 3 / T-310); (2) `Purchase EGP 200.00 at shop card *5555` is then stored as `amount 400 USD, original 20000 EGP, amount_estimated 1, fx_rate_source daily` (reproduced). Every later local purchase on that card becomes «≈ $4.00», missing from the EGP totals. `_foreignAmountOf` treats EGP as not foreign for this institution, so no bank message can ever reconcile it, and the ≈ stays forever. Cross-task: T-310 then refuses to link this card to the EGP account (currency mismatch), and if the user fixes the card's currency to EGP in the T-311 review, these rows stay «≈ USD 4.00» on an EGP card; the only correction offered is «I have the amount in USD» (`billedCurrency = t.amount.currency`, `transaction_detail_screen.dart:744`), and a plain amount edit in EGP keeps `amount_estimated = 1` (`_fxOf` returns null when the currency differs, `drift_transaction_repository.dart:243-258`). The same path also converts an EGP purchase on a genuine USD card (scenario `Purchase EGP 200.00 … card *7777` on the USD test card → ≈ USD 4.00). | In `_fxPlan` shape (b), convert only when the message currency is foreign to the institution, i.e. the same test as `_foreignAmountOf` (`amount.currency != institution defaultCurrency`); a home-currency message on a foreign-currency account keeps today's shape. Add a test for both inputs above (new USD-created card, existing USD card). Keep the "no silent foreign" proof honest for that case (either an `fxRateMissing`-style item or a documented exception). Whether a card first seen through a USD-only purchase should be created in the institution's home currency is a T-310 rule question for the PO (Part 2), not part of this fix. |
| m1 | minor | `ingest_raw_messages.dart:1273-1283` + `_foreignTwin` | A **rate-missing row is never reconciled**. Input: no `fx_rates` row; SMS `Purchase USD 31.00 at shop card *1234`, then the notification copy `Purchase USD 31.00 at shop (EGP 1,550.00)` one minute later. Result: two rows, `USD 31.00` (original NULL, open `fxRateMissing`) on the EGP card **and** `EGP 1,550.00` exact on `inst:zbank` (reproduced). `foreignTwinCandidates` needs `original_currency`, which the kept row doesn't have. Same as main (not a regression), but the purchase is counted twice. | FU-416 (owner: T-309 lane): let `foreignTwinCandidates` also match a row with `original IS NULL`, `currency = F.currency`, `amount = F` and an open `fxRateMissing` item; on merge apply the bank amount (original ← kept amount) and resolve the item. |
| m2 | minor | `ingest_raw_messages.dart:1440-1460` (`settles` / `crossChannel`) | **Same-source posted → posted** is never reconciled. Input (rate 50.00): `Purchase USD 31.00 at shop card *1234` (posted, estimate) then, one hour later from the same SMS sender, `Purchase USD 31.00 at shop card *1234 (EGP 1,550.00)` → two rows, ≈ 1,550 and exact 1,550 (reproduced). Follows the binding "same matching rules as today", so not a builder error, but "≈ until the bank confirms" will not work for banks that confirm by a second SMS. | FU-417: PO question (Part 2) whether a same-source "billed" message may settle an estimate (same last-4, merchant, original, within N days). |
| m3 | minor | `drift_transaction_repository.dart:262-280`, `transaction_detail_screen.dart` `_saveFx` | After «عندي المبلغ بالجنيه» fixes a rate-missing row, its open `fxRateMissing` review item stays open (a stale card in the review queue). | FU-418: resolve the row's open `fxRateMissing` item in the same edit transaction. |
| m4 | minor | `ingest_raw_messages.dart:1381-1385` | The 72 h freshness is measured from *now*, not from the purchase: the onboarding inbox scan converts months-old USD purchases at today's rate (marked ≈, so not silent). Matches the PO's "today's rate" wording; worth a sentence in D-97. | FU-419: PO/docs note; optional: use the rate only for purchases within 72 h of `as_of`, else `fxRateMissing`. |
| n1 | nit | `packages/zaghlol_parsing/lib/pipeline/parsing_pipeline.dart:344-347` | A bad fee is reported as `ParseReason.originalAmountInvalid`. | FU-420 (optional): own reason code. |
| n2 | nit | `drift_transaction_repository.dart:262-275` | The rate-missing path accepts a billed amount in any currency other than the row's; the UI always passes the account currency, but the repository does not check it. | Part of FU-418: compare with the account's `default_currency`. |
| n3 | nit | `app/assets/registry/institutions/nbe.json:185,228` | Template `version` jumped 1 → 12 (registry version) instead of 2. Harmless if nothing compares versions numerically across templates. | none |

---

## T-310 (C3): per-currency account month, link refusal, Money tab grouping, account detail month card

**Verdict: APPROVED** (minors only).

### AC → test map
| AC | Result | Evidence |
|---|---|---|
| USD salary + USD card purchases → USD in/out/left; EGP unchanged | PASS | `account_month_test.dart` |
| Linking across currencies refused | PASS | `card_link_currency_test.dart` (domain + data: refused inside the repository transaction with `ACC_CURRENCY_MISMATCH`, multi-currency account accepts) |
| Widget tests ar/en for 2a and 2b; goldens | PASS (widget); goldens via app-regen | `account_multicurrency_test.dart`, `money_tab_test.dart`, `*_multicurrency_golden_test.dart` |

Checked: `accountMonthOf` sums only posted, live rows in the requested currency, skips internal and paired legs, nothing converted; the provider pages through all rows with a ±1/2-day UTC slack and filters by local day. `orderLinkTargets` never suggests a mismatched target, and the picker only shows the reason. Guard is in the repository, not only the UI.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|---|---|---|---|
| m5 | minor | `app/lib/features/accounts/presentation/money_tab.dart:776-777` | Linked-card line is built by concatenation with ASCII `': '` and `', '` (Arabic should use «،»); the a11y label says "cards draw from this" without the card names. | FU-421: one l10n string with a list placeholder (ar `،`). |
| m6 | minor | `account_month_card.dart` / `account_month_provider.dart` | The month card sums T-309 estimates without any ≈ (the day header shows ≈, the month card doesn't). Not required by T-310's AC; inconsistent with D-29's "never silent". | FU-422: show ≈ when any counted row is estimated. |
| n4 | nit | `card_link.dart` `linkCurrencyMismatch` | Links that already cross currencies (made before this rule) are kept silently. | none (note for D-98) |

---

## T-311 (C3): one-by-one review after the SMS import

**Verdict: APPROVED** (minors; one PO question carried by the builder, assumption 1).

### AC → test map
| AC | Result | Evidence |
|---|---|---|
| Flow order, progress, prefilled guesses | PASS | `account_review_screen_test.dart` |
| Suggestion not applied until confirm | PASS | `account_review_screen_test.dart`, `account_review_actions_test.dart` (`linkCard` only with `linkToId`) |
| «ده مش بتاعي» hides and is reversible (Undo) | PASS | `account_review_actions_test.dart`, screen test |
| Skip leaves the badge; new account later triggers one review | PASS | `account_review_entries_test.dart`, `app_shell_test.dart`, `account_review_test.dart` (pending = live, not hidden, not cash, not in done) |
| Currency re-label asks / refused with credit limit or links; nothing converted | PASS | `account_review_actions_test.dart`, screen test (dialog) |
| Goldens ar/en light/dark | via app-regen | `account_review_golden_test.dart` |

Checked: no amounts in the flow; settings value (`account_review_done`) is account ids only, in the encrypted settings table, with a strict codec; the DAO relabel is in the data layer (widgets go through `AccountReviewActions`).

### Findings
| # | Severity | File:line | Issue | Required change |
|---|---|---|---|---|
| m7 | minor | `app/lib/features/accounts/data/account_review_providers.dart:120-149` | `save` is not atomic: the currency relabel (`_dao.updateById`) commits before `update` / `linkCard`, so an `ACC_LINKED` or `ACC_CURRENCY_MISMATCH` throw leaves the new currency saved and the step not done. | FU-423: run the three writes in one DB transaction (or relabel last). |
| m8 | minor | `app/lib/features/accounts/presentation/review/account_review_screen.dart:518-523, 644-652` | Foreign note is wrong after a USD → EGP relabel: `foreignCodes` is computed against the *stored* currency (USD), so it contains `EGP`; with the chip set to EGP the note says «its foreign-currency purchases will count in pounds», while the USD rows are not converted (the confirm dialog says the opposite). Input: USD-created card (see M1) with one USD and one EGP purchase, user picks EGP. | FU-424: compute the note against the chosen currency and only for rows with an original in another currency; hide it when relabelling. |
| m9 | minor (cross-task, after M1 is fixed) | `account_review_providers.dart:122-133` | Relabelling a USD card to EGP leaves its USD-only rows as foreign amounts on an EGP account with no `fxRateMissing` item and no ≈ (the T-309 bug state; only the detail banner, computed live, shows it). The dialog asks first, so it isn't silent at the time, but nothing in the review queue follows up. | FU-425: on relabel, add an open `fxRateMissing` item for each expense/refund row left in the old currency without an original. |
| n5 | nit | `app/lib/core/settings/settings_keys.dart:346` | More than 300 done ids (or one id outside the pattern) decodes as null → default empty set → every account becomes pending again. | none now; note in the key's doc. |
| PO | — | T-311 assumption 1 | "Not mine" hides the account but its transactions **still count** (D-69). The task text says they stop counting. Builder correctly did not invent an exclusion. | Lead: confirm with the PO (Part 2); separate task if they must stop counting. |

---

## Cross-task combinations checked

| Combination | Result |
|---|---|
| Card created in USD by a USD-only SMS (T-309 assumption 3) → later EGP purchases | **M1** (converted to ≈ USD, never reconcilable) |
| Same card → link to the EGP account (T-310) | refused with the reason (correct per D-98), leaving the user stuck until T-311 relabel |
| Same card → T-311 relabel USD → EGP | asks (correct); leaves ≈ USD rows (M1) and USD-only rows with no review item (m9); misleading foreign note (m8) |
| EGP card with T-309 estimates → T-311 relabel EGP → USD | allowed (no credit limit, not linked); estimates stay EGP with original USD; a later bank message still reconciles (matches on original, `currency <> USD`). Acceptable |
| T-310 link after a T-311 relabel in the same step | consistent: relabel first, then `linkCard` checks the stored (new) currency |

## Follow-ups proposed (next free number after FU-415)

FU-416 (m1), FU-417 (m2, PO), FU-418 (m3 + n2), FU-419 (m4, PO/docs), FU-420 (n1), FU-421 (m5), FU-422 (m6), FU-423 (m7), FU-424 (m8), FU-425 (m9). The Lead adds them to `docs/implementation-status.md` with owners (T-309 lane for 416–420, T-310 for 421–422, T-311 for 423–425).

## Notes for the Lead
- Fix round: M1 only (T-309 lane; small, about 10 lines plus two tests). A Lead delta check is enough if it stays under ~30 lines with a failing-without test.
- Unverified here: db-platform v7→v8 on device, goldens, Android/iOS builds.

---

## Delta re-review (fix89)

Scope: `git diff 6670aea36 ba87f54d0` (13 files, production: review DAO constants, transactions DAO, `ingest_raw_messages.dart`, ingest store port/impl, `ingest_records.dart`, `drift_transaction_repository.dart`). Reviewer: Opus, read the production diff and traced the paths below; ran the checks.

**Verdict T-309: APPROVED.** No blocker or major.

| Check | Result |
|---|---|
| `flutter analyze` (app) | No issues |
| `flutter test -x golden test/features/ingestion test/features/transactions test/features/accounts test/core/db test/features/capture test/ingestion` | +2205 ~1, all passed |

### Traced

- **M1 closed.** `_fxPlan` returns the message as stated when `amount.currency == home` (same test as `_foreignAmountOf`): EGP 200 on a USD card is stored EGP, exact, no original/rate/estimate/item. A foreign-to-institution amount still converts. `_newAccountCurrency` creates a card first seen by a foreign-only expense/refund in the home currency unless the message states a balance/limit (that currency wins); messages with an original, home-currency messages and non-FX directions keep today's rule. Home lookup is `registry.byCode(inst)?.defaultCurrency`; `defaultCurrency` is a required field of every registry institution (`registry_schema.dart:365`), so a non-Egyptian institution (SAR bank etc.) uses its own currency. Unknown institution (null): `_newAccountCurrency` falls back to the message currency, `_foreignAmountOf` needs an explicit original, and `_fxPlan` converts only a non-account currency (today's behaviour). Acceptable fallback.
- **FU-416 cannot merge two purchases.** The rate-missing candidate needs: same institution and direction, no original, currency and minor equal to the foreign amount, account currency different from it, an open `fxRateMissing` item, time window, and then the unchanged gates (`last4Compatible`, `merchantCompatible`, cross-channel/pending-settle windows, `hasCrossChannelCopy`, exactly one match). Traced inputs: same amount, different merchant: merchant incompatible, no merge. Different card (last4): incompatible. Two kept rows, same amount and merchant: two matches, no merge, `possibleDuplicate`. Same merchant, second real purchase from the same source and both posted: neither cross-channel nor settle, no merge (a different-source second purchase within the cross-channel window is the existing T-286 rule, unchanged). `includeRateMissing` is only true for a message that carries the bank's amount in another currency. A user-verified kept row: `replace` false, status only, `settledAmountDiffers` item. A billed amount not in the account's currency: merged as a copy, no amount change, item stays open. Money stays integer (`impliedRateE9`, `Money`).
- **Resolution scope.** Both `resolveOpenReviewsOf` (DAO and store) filter by `txn_id`, open, `low_confidence`, payload reason `fxRateMissing`; the bank path runs after the row update in the ingest batch, the edit path inside `_dao.inTransaction`. An already-resolved item is not rewritten; no other row's item can be touched.
- **FU-418.** A kept row accepts an `FxBilledAmount` only in the account's own currency (`fx.billed.currency.code == accountCurrency`), else `TXN_INVALID`; the kept amount becomes the original; item resolved with `fx_user_amount` when the row ends in the account's currency. Plain edit of a converted row clears `amount_estimated`, sets source `user` with the implied rate; an edit in the original's own currency drops original, rate and source (M1 leftover cleared). Account currency is read for the edited-to account (`edit.accountId ?? current.accountId`).
- **Privacy.** Payloads carry amounts, rate and codes only; no message text added to payloads, logs or diag.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|---|---|---|---|
| m10 | minor | `drift_transaction_repository.dart` `_fxOf`, plain-amount branch | The plain amount edit of a converted row now accepts any currency other than the original's, not only the row's/account's. Input: USD-stored estimate (account USD, original EGP 200), user types EUR 5.00: the row becomes EUR on a USD account with source `user` and an EGP→EUR implied rate. Documented in T-309 assumption 11, so by design, but it leaves a row in a currency that is neither the account's nor the original's. | None before merge. Follow-up FU-426: restrict to the account's currency or the original's (else `TXN_INVALID`), or confirm the PO wants it. |
| n3 | nit | `drift_transaction_repository.dart` end of file | The reason/resolution strings are repeated as private constants to keep the layer off the review DAO; they can drift from `ReviewReason`. | FU-427: a test asserting equality with `ReviewReason.fxRateMissing` / `fxRateMissingUserResolution`, or import the constants. |

### Follow-ups proposed (next free after FU-425)

FU-426 (m10), FU-427 (n3). The Lead adds them to `docs/implementation-status.md`.

### Not verified here

db-platform on device, goldens, Android/iOS builds.
