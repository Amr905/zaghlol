# Batch review — M12-2 (`batch/2026-12-08-m12-2`)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers security/privacy for the C4 task) |
| Date | 2026-12-08 |
| Diff | `git diff batch/2026-12-08-m12-1...batch/2026-12-08-m12-2` (stacked on M12-1, which has its own review) |
| Tasks | T-434 (C4), T-427 (C3), T-429 (C3), T-432 (C1, Lead spot-check only, not reviewed here) |

Tests run (one or a few files at a time because of RAM): `migration_v10_test`, `fees_repository_test`, `fee_category_backup_test` (32 pass); `ingestion/fee_ingest_test` (20 pass); `packages/zaghlol_parsing test/fees/fee_type_test.dart` (46 pass) and `test/chat` (332 pass); `ask_chart_answers_test`, `coming_up_overdue_test`, `next_due_overdue_test`, `forecast_screen_test` (92 pass). `flutter analyze` on the changed `lib/` paths: clean.

| Task | Verdict |
|------|---------|
| T-434 | **APPROVED** |
| T-427 | **APPROVED** |
| T-429 | **APPROVED** |
| T-432 | Lead spot-check (C1) |

No blocker or major findings. Every minor and nit below is a follow-up.

---

## T-434 — "Mark as a fee" moves the row to Fees; "Not a fee" puts the old category back (C4)

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Mark → `sys:fees`; unmark → exact previous category (null and archived included) | PASS | `fees_repository_test.dart` group "the Fees category (T-434)": restore, uncategorised, archived, parser fee → uncategorised, later move out of Fees wins, missing kept category → uncategorised, mark again keeps the newest old category; "without a Fees category the mark leaves the category alone" |
| Spend from `CycleRepository` / `ChartRepository` identical; category totals move | PASS | `fees_repository_test.dart` "spend identical; category totals move to Fees and back (negative proof: spend unchanged)" uses both repositories |
| Migration v9 → v10 and backup round trip | PASS | `migration_v10_test.dart` (frozen statements vs dumps, opener v9→v10 with row preservation, v1→v10, failure → restored, pre-v10 mark → uncategorised); `fee_category_backup_test.dart` (backup → wipe → restore → "Not a fee" restores) |
| ≤ 3 negative proofs: unmark restores, re-parse keeps, spend unchanged | PASS | the three labelled tests in `fees_repository_test.dart` and `fee_ingest_test.dart` "re-parse keeps the fee category choice (T-434)" |
| No `double` money; nothing new to the backend; checks green | PASS | diff has no `double` money or network code; analyze clean on changed files |

Production logic checked by reading: `markAsFee` is one `UPDATE` whose right-hand sides read the pre-update row, so the kept values are the real old ones. It is guarded by `feeMarkableWhere` (direction `expense`), so marking twice cannot overwrite the kept category. `unmarkFee` handles every case in the design note. The restored source/id pair keeps the row's own source/id consistency. The ingest hint (`ingestEventCategoryOf`) is reached only for new rows or for `!isUserVerified && categorySource == none` rows (`ingest_raw_messages.dart:2427,2453`), so a user's choice is never overwritten. The `feeTypeOf` wrapper (`atm` → `card` without an other-bank cue) is applied in one place (`template_extractor.dart:359`). User marks don't go through it.

### Security / privacy
| # | Rating | File:line | Issue | Required change |
|---|--------|-----------|-------|-----------------|
| S1 | Info | `app/lib/core/db/migrations/v10_fee_category.dart:17` | Additive `ALTER TABLE` only, no backfill. A failure restores the byte-identical v9 file (tested). Older backups restore through the step with NULLs. | None. |
| S2 | Info | `app/test/fixtures/sms/nbe/fee_atm_*_other_bank.json` | New fixtures are synthetic (fake last4 `4567`, round balances). No raw SMS logging was added. | None. |
| S3 | Info | — | The new columns stay on the phone: they travel only inside the encrypted whole-DB backup, CSV/XLSX export is unchanged, and no backend or LLM path reads them. | None. |

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/core/db/daos/transactions_dao.dart:524` (`_feesExists`) | The mark checks only that `sys:fees` exists. Ingest's hint applies only when the category is live (not archived). If Fees can be archived, a mark moves the row into an archived category, while ingest leaves it uncategorised. | Follow-up: decide whether an archived `sys:fees` blocks the move (add `AND c.archived_at IS NULL` or the live-category rule), or record that system categories can't be archived. |
| 2 | nit | `app/lib/core/db/daos/transactions_dao.dart:521` | `feesCategoryId` duplicates `kFxFeeCategoryId` (`ingest_rules.dart:157`). Both are `'sys:fees'`. | Keep one constant (core) and import it. |
| 3 | nit | `packages/zaghlol_parsing/lib/fees/fee_type.dart:107-116` | `'non nbe'` is a bank-specific cue in the bank-neutral fee typer. | Move it to the NBE template data later, or leave a comment saying why it is here. |

---

## T-427 — Dues: overdue bills, digits and money signs on the forecast (C3)

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| 1. Overdue bill shown as overdue, first, in Coming up and on the Home strip | PASS | `coming_up_overdue_test.dart` (ar/en × light/True Black), `next_due_overdue_test.dart` (ar/en × light/dark), `domain/next_dues_overdue_test.dart`, `overview_queries_test.dart` |
| 2. Arabic digits in «متوسط آخر ٣ شهور» | PASS | `forecast_screen_test.dart` "T-427: average label digits, money sign, weekdays" |
| 3. Signed money on S-26 rows reads like Home | PASS | same test (sign inside the run, no `−` before currency) |
| 4. English axis short weekdays | PASS | same test (`Sat` found, no one-letter labels) |
| Hide-amounts still masks | PASS (by reading) | amounts still go through `chartMoney` / `format.money`, which apply `hideAmountsProvider`. No new test asserts it. |
| No hard-coded strings; new string in both ARBs + copy deck | PASS | `homeNextDueOverdue` in ar/en ARB and `copy-deck.md` |
| List goldens that will change | PASS (listed) | the design note says the `forecast_golden_test.dart` goldens change |

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor (process) | `app/test/features/forecast/presentation/forecast_golden_test.dart` | The builder says the S-26 goldens (en axis, row signs) change, but no regenerated PNGs are in the diff. The app-ci `golden` job will fail on this batch until they are regenerated. | Lead: run the `app-regen` workflow on the batch branch before the batch GitHub run. |
| 2 | nit | `app/lib/features/insights/data/chart_repository.dart:423-426` | The `forecastDues` doc still says "Unlike [upcomingDues] it keeps the first overdue charge" and "[upcomingDues] … is left as it was". Both are now false. | Update the comment. |
| 3 | nit | `app/lib/features/insights/domain/overview_models.dart:113` | `duesUntil` (hero pace) still skips the overdue due that Coming up now lists first. The design note says this is on purpose, but the hero's "dues left" figure can now leave out a bill shown just below it. | Follow-up: confirm with UX whether the hero should count the overdue due. |
| 4 | nit | — | No test for hide-amounts on the new overdue rows. | Add one assertion in `coming_up_overdue_test.dart` when the file is next touched. |

---

## T-429 — Ask answers (C3, incl. `packages/zaghlol_parsing` parser change)

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| 1. Biggest expense without a place: no «عند الإجمالي»; category named when known | PASS | `ask_chart_answers_test.dart` (new `chatAnswerBiggestNoPlace*` cases) |
| 2. Currency names instead of ISO codes in multi-currency answers | PASS (partly) | `ask_chart_answers_test.dart:1092` (`بالجنيه:`); see finding 2 |
| 3. Pace answer prints the compared range | PASS | `chatAnswerPaceNoBudget` takes `{range}` (ar/en/copy deck); `ask_chart_answers_test.dart:258` and the text test |
| 4. «فاضل كام للسفر / للاكل / لكارفور» answered on the phone | PASS | `ask_chart_answers_test.dart:1142-1170`; parser suite `test/chat` (332) still green |
| 5. Tightest day: «≈» only | PASS | `ask_chart_answers_test.dart:1123` |
| No `double` money; nothing new sent; no hard-coded strings | PASS | the new paths answer locally (`_budget` → `_spend`/`AskBudgetAnswer`), never the online helper |

Parser change checked by reading (`ask_parser.dart:241-247`): the fallback is used only when no intent reaches `minIntentScore`. It now also accepts a lone budget-left cue that ranks first. A strong goal question still wins through the +150 goal-left boost before this point, so FU-529 m-3 still holds (its test passes).

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| 1 | minor | `app/lib/features/ask/data/ask_providers.dart:102-113` | `categoryBudgets` calls `budgetProgressFor(ref, …)`, which uses `ref.watch` (`budget_providers_ui.dart:102-104`, and `_loadBudgetBasis` watches `cycleBudgetRowsProvider`). It runs inside a callback after `askEngineProvider` has built. Every other callback in this provider uses `ref.read` on purpose. After the first category "left" question, `askEngineProvider` and `llmAskFlowProvider` (which watches it) rebuild on every `cycleDataVersionProvider` bump, i.e. every transaction change. | Follow-up: use a read-only variant (`ref.read`-based basis loader) for the Ask callback. |
| 2 | minor | `app/lib/core/l10n/app_ar.arb` (`chatAnswerCurrencyLead`) | Only 7 currencies get an Arabic name. Any other currency (QAR, JPY, …) still prints «بـQAR:», the defect the task describes ("every multi-currency Ask answer"). | Follow-up: use the app's currency display name or symbol source for the `other` branch, not the ISO code. |
| 3 | nit | `app/lib/core/l10n/app_en.arb:11858` (`chatAnswerPaceDrivers`) | It still says "against the same days last month" without the range. The head sentence now prints the range, so it reads fine, but the wording is still loose. | Optional wording pass. |
| 4 | nit | `packages/zaghlol_parsing/lib/chat/ask_parser.dart:241` | The parser change has no test in the package's own `test/chat/ask_parser_test.dart`. It is covered only through the app engine test. | Add the «فاضل كام للاكل / لكارفور» parse cases to the package test. |

---

## T-432 — CSV export holds transactions only (C1)
Not reviewed here (Lead spot-check per CLAUDE.md §6). Files: `export.dart`, `export_ports.dart`, `export_screen.dart`, ARB key `exportsMainCsvGoalsNote`, tests `goals_export_test.dart`, `export_screen_test.dart`.

## Checklist
- [x] `flutter analyze` clean (changed `lib/` paths)
- [x] Tests added and passing (files run listed above)
- [x] RTL + LTR verified (ar/en widget tests for T-427; ar/en text tests for T-429)
- [x] No hard-coded strings
- [x] No `double` money, explicit currency
- [x] No sensitive data in logs or fixtures
- [x] Stays within each task's scope

## Notes for the Lead
- Before the batch GitHub run, regenerate the S-26 goldens with `app-regen` on this branch (T-427 finding 1).
- File the minors as follow-ups: T-434 #1, T-429 #1 and #2, T-427 #3.
