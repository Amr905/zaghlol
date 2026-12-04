# Batch review — M10-4 (`batch/2026-12-04-m10-4`)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers security / data safety for T-399 and the C4 data code in T-391) |
| Date | 2026-12-04 |
| Diff | `git diff origin/main...origin/batch/2026-12-04-m10-4` (head `575f521c`) |
| Tasks | T-399 (C4 backup/export), T-391 (C2 UI + C4 data code FU-506), T-394 (C3 recap), T-389 (C2 forecast UI), T-393 (C2 Home) |

## Verdicts

| Task | Verdict | Blocking findings |
|------|---------|-------------------|
| T-399 | APPROVED | none (security: no High/Medium) |
| T-391 | **CHANGES_REQUESTED** | M-1 "Mark as a fee" on a cash payment or a cash withdrawal changes spend (cash cover reads `expense` only); the "spend unchanged" test is vacuous |
| T-394 | APPROVED | none |
| T-389 | APPROVED | none |
| T-393 | APPROVED | none |

## Checks run (this worktree)

| Check | Result |
|-------|--------|
| `flutter gen-l10n` | no diff: generated l10n files match the ARB files |
| `flutter analyze` (app) | clean |
| `dart format --set-exit-if-changed lib test` | 0 changed |
| `packages/zaghlol_domain` `dart test` | 698 passed |
| `app` focused suites (Lead's list) `--exclude-tags golden,benchmark` | 4027 passed, 1 skipped, 0 failed (includes the notifications/settings/diag registry tests T-394 touched) |
| `app` `test/features/mascot test/features/goals` | 213 passed |

Goldens not run here (they fail in this workspace even on `main`; GitHub is the judge). The Home first-frame benchmark (T-393 AC) was not run here (tag `benchmark`); it needs the GitHub/runner result.

---

## T-391 — Fees UI (S-27, Overview card, S-12 fee line) + FU-506 data code — CHANGES_REQUESTED

Read in full: `features/fees/**`, the S-12 hook, `transactions_dao.dart` (`setFeeType`, `markAsFee`, `unmarkFee`), `fee_notes_dao.setType`, `upsertFeeNoteUnlessUserOwned` (port + Drift), `_reparseFees`, `z_mascot_bubble.dart`. Traced every query that filters on `direction`.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Goldens ar/en, light/True Black, hide-amounts | PASS (baselines from app-regen; judged on GitHub) | `fees_golden_test.dart` (radar, card, S-12 line) over the variants, masked variant |
| Card hidden until a fee exists; not in "All charts (12)" | PASS | `fees_ui_test` "hidden until a fee exists", "sits after Coming up on the Overview tab"; `FeesOverviewCard` is in `overview_tab.dart`, not in the chart catalogue |
| Tip names no bank, product or provider | PASS | `fees_ui_test` "the tip names no bank, product or provider"; templates take only count + amount (`feeTipOf`) |
| RTL/LTR, no `double` money, nothing sent | PASS | directional insets; integer minor units; no network code |
| analyze / format / tests | PASS | see checks |

### How marking/unmarking touches spend (Lead question 1)

Spend totals read `direction IN ('expense','fee','transfer_out')` everywhere that sums spend: `chart_repository.dart:65` (`_spendCond`, all Insights charts, forecast everyday figure), `cycle_totals.dart:133-137` (`_spendDirections`: Home hero, safe-to-spend, budget, category totals, streak spend, recap). The category does not change, so category totals are unchanged. `chart_repository.dart:322` is only the "is there a cash payment in the period" probe, not a total. Export writes the row's direction as stored. So for an ordinary card/bank expense, marking or unmarking changes no figure.

The exception is the **cash cover** (CAT-cash), which reads `direction = 'expense'` only (`core/db/cash_cover_sql.dart:23`) — see M-1. Other `expense`-only readers lose the row after marking, without changing a total: reimbursement eligibility (`reimbursements.dart:242,414`, so an existing reimbursement link on a marked row can no longer be managed), pending→posted status matching (`drift_ingest_store.dart:187`), recurring detection (`recurring_repository.dart:139`), duplicate check (`notification_providers.dart:252`), inflation index (`chart_repository.dart:1520`), recap top merchant (`recap_builder.dart` `_merchantKeys`). All acceptable for a real fee **except** the status matcher (a marked *pending* row no longer receives its posted/declined update; a declined pending fee would keep counting).

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** (money figure) | `app/lib/features/transactions/presentation/detail/transaction_detail_screen.dart:174-180`; `app/lib/core/db/daos/transactions_dao.dart:112-129`; `app/lib/core/db/cash_cover_sql.dart:23`; `app/test/features/fees/fees_repository_test.dart:46-53` | "Mark as a fee" is offered on every non-exchange expense. The cash pool (`cash_ev`) counts only `direction = 'expense'`. Marking a **cash payment** (expense on a cash account) takes it out of the pool: its cover becomes 0, so it is counted in full while the withdrawal that paid for it is also counted (double count; or a later payment takes the freed cover). Marking a **cash withdrawal** (`sys:cash` on a bank account) removes it from the pool, so later cash payments stop being covered (double count again). Marking a **pending** expense hides it from `statusCandidates` (`drift_ingest_store.dart:187`). The write also raises no `TransactionsChanged` (`fee_actions.dart:29` bumps only `feesBumpProvider`), so the cached cycle/charts keep the old figure until the next event. The test's `spend()` is `sum(amount_minor)` over all rows, which passes whatever the direction does, so it proves nothing about spend. | Restrict `markAsFee` (DAO `where` and the menu condition) to rows that are `posted`, `is_internal = 0`, not on a `cash` account, category not `sys:cash`, and with no offset link / split (or extend the cash CTE and the other readers to `fee`, which is a wider change). Keep the menu and DAO rules identical. Replace `spend()` in the test with the real path (`CycleRepository.totals` or `aggregateCycle` over `loadRows`, and one `ChartRepository` spend figure) and add one case each: cash payment and `sys:cash` withdrawal → menu hidden / DAO returns 0, spend unchanged. Publish `TransactionsChanged` after a successful mark/unmark (cheap, keeps every cache honest). |
| m-1 | minor | `app/lib/core/db/daos/transactions_dao.dart:112-129` | Marking does not move the row to `sys:fees`. FR-FEE-06 says fees count "under the system category Bank fees"; parser fee rows are put there (`ingest_rules.dart:157`, T-374 backfill). A marked row keeps e.g. Groceries, so the Bank fees category under-reports and the same fee shows in two places (radar + Groceries). Moving it needs a way back on unmark (the original category is not stored). | PO/architect decision; FU. Options: move to `sys:fees` with `category_source = 'user'` and on unmark leave it for the user to re-categorise, or document "radar only" as the rule for marked rows. |
| m-2 | minor | `app/lib/features/fees/data/fees_repository.dart:182-190` | Removing or retyping a **note** sets `is_user_verified = 1` on the parent. That flag stops the recategoriser, the event-category backfill and the LLM categoriser for the whole transaction (`recategorizer.dart:72,142,267`, `event_category_backfill.dart:72,95`, `llm_cat_feedback.dart:146`), although the user only spoke about the fee. Acceptable as a v1 trade-off (the user did touch the row), but broader than needed. | FU: a tombstone for a removed note (e.g. a `fee_notes` row state or a small `fee_note_dismissed` set), then drop `_verify`. |
| m-3 | minor | `app/lib/features/ingestion/data/drift_ingest_store.dart:1150`; doc `ingest_raw_messages.dart:2175` | `upsertFeeNoteUnlessUserOwned` skips whenever a note exists, so a re-parse no longer refines an untouched note (amount or type fixed in a newer registry); before FU-506 it was replaced. The doc comment still says "written again it is replaced". | FU: only skip when the note was user-set (needs a marker, same as m-2), or accept and fix the comment. |
| m-4 | minor | `app/lib/features/fees/data/fees_repository.dart:61-63` | Refunded-fee netting subtracts every `offset_links` row, including links whose source is deleted, pending/declined, or on a hidden account. Spend (`_linked`, `chart_repository.dart:44-48`) only nets live, counted sources, so the radar can drop a fee that spend still counts. | Reuse the `_linked` conditions (source live, counted account, posted/pending). |
| m-5 | minor | `app/lib/features/fees/data/fees_repository.dart:103-109` | `currencies()` note branch ignores `accountCountsSql` and `t.direction <> 'fee'`; `entries()` requires `t.currency = f.currency`. A currency with only hidden-account notes (or a note in another currency than its parent) gets a tab that shows "no fees". | Same filters in both queries. |
| m-6 | minor | FR-FEE-07; FR-FEE-04 | Not built: card/account filter on S-27 and "remember as a rule". Neither is in T-391's scope or ACs (§2 S-27 has only the period chip), both are priority S. | FU, not a blocker. Owner: next fees UI task or T-401 gap list. |
| n-1 | nit | `app/lib/core/db/daos/transactions_dao.dart:95` | `setFeeType` has no `deleted_at IS NULL` guard, unlike `markAsFee` / `unmarkFee`. | Add it. |

**Mascot bubble (`z_mascot_bubble.dart:119-130`):** the `Semantics(label: a11yAmounts(...), excludeSemantics: true)` wrapper returns the text unchanged when it has no `****`, so screen readers hear the same as before; with a mask they hear "amount hidden". `AppLocalizations.of` is non-null (`nullable-getter: false`) and every user of the bubble sits under the app's localisations. Safe. The only change: the bubble's text is no longer a separate semantics node (one label), which is what we want.

**Included fee (question 2):** first ingest writes a note and no row (T-390 tests still green); re-parse goes through `_reparseFees`, which "never adds a transaction", and `upsertFeeNoteUnlessUserOwned` can only skip a write, never add one. No spend query reads `fee_notes`. Radar totals are per currency (`entries(currency, …)`, `summarizeFees`), never summed across; the Overview card and switcher are per currency.

### Security / data (C4 part)
No High/Medium beyond M-1 (a money-figure issue, not a leak). No logging of amounts or ids; errors are generic; writes go through `guardWrite`; note removal/retype run in one DB transaction.

---

## T-399 — Backup / restore / export cover PLAN-AHEAD data — APPROVED

Read in full: the design note, `export.dart` diff, `goals_export_source.dart`, `export_ports.dart`, `goals_repository.countedEntriesOfAll`; `plan_ahead_backup_test.dart` (riskiest) read in full.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Round trip with goals → wipe → restore → identical rows | PASS | `plan_ahead_backup_test` "AC1 round trip…", "AC1 on another phone…" (dump equality over every backed-up table) |
| Older backup restores with no goals, no error | PASS | "AC2: a backup made before v9 (schema v8)…" (five tables empty, `fee_type` backfill untouched) |
| Negative proofs: no dangling goal entry; newer schema refused | PASS | "NP1: … missing transaction is refused", "NP1: … missing goal is refused", EC-26 newer schema; `expectRefused` compares a full dump of the live DB and checks the work dir is gone |
| RTL/LTR, no `double`, nothing sent | PASS | no UI; integer `goldGramsText`, `Money.toCanonicalString`; no network |
| analyze / format / tests | PASS | |

### Security / data review (question 3)
- **No key / crypto / format change:** nothing under `features/backup/` or `core/crypto` changed; no `contentsVersion` bump; `snapshot_tables.dart` untouched (T-381 already listed the tables).
- **Dangling entry:** refused (`corruptContents`) by the existing `PRAGMA foreign_key_check`, not dropped; the live DB dump is identical after the refusal. Soft-deleted parent restores as stored and stays uncounted (T-404 rule).
- **Settings travel whole:** secrets/keys live in `secure_state` (device table) and never travel. New keys: `recap.built_through` travels with the `recaps` table from the same snapshot, so they agree: restoring onto another phone does not rebuild an existing recap (`insertOnce`), and an older backup only lets the builder build the just-ended cycle from the restored data (fine). OS-scheduled alarms are not in the backup; a pre-restore alarm can still fire once (same as every other scheduled alert today). Nothing device-only among the new keys.
- **Export:** goals are read only after `GoldGate.exportPreviewOnly` (preview never includes them); free text through `neutralizeFormula`; `id`, `kind`, `status`, `target_date` are codes/dates; amounts exact strings; numeric columns written as numbers only when ≤ 15 digits. A failing goals read fails the whole export (fail closed).

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-7 | minor | `app/lib/features/export_import/application/export.dart:764-773`; `export_screen.dart:81-88` | CSV with goals: the user saves the transactions file, then backs out of the **goals** dialog. `extra.add(file)` runs anyway (the check is before the write, not after), the loop then stops before the entries file, and the screen shows "ready" (`saved` is true from the first file). The user is not told that two more dialogs come or that only one of three files was saved. No data loss (the user chose to cancel), but `ExportWritten.extraFiles` lists a file that was not written. | Check `lastSaved` after each write and add only saved files; when `extraFiles.length < 2` with goals present, show a short "goals files not saved" line (or a one-line notice before the first dialog that three files follow). |
| n-2 | nit | `app/lib/features/export_import/presentation/export_ports.dart:28-32` | `saved` and `lastSaved` overlap; `saved` now means "any file saved". | Rename to `anySaved` or document at the call site. |

---

## T-394 — Recap builder, storage, notification — APPROVED

Read in full: `features/recap/**`, the resume wiring, `RecapsDao.pruneKeepLast`, `GoalsRepository.entriesNetInCycle`, notification type/channel changes, Kotlin channel list.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| < 14 active days → no row, no notification | PASS | "13 days: no row; the cycle is still marked handled", notice tests ("not qualifying cancels") |
| Payload holds no rendered text | PASS | "payload holds no rendered text, only figures and ids"; `recap_figures_test` round trip |
| Hidden accounts not counted | PASS | "hidden accounts are not counted (D-101)" |
| RTL/LTR, no `double`, nothing sent | PASS | BigInt for bps; integer minor units; no network |
| analyze / format / tests | PASS (full set re-run here, see "Test run") | |

### Review (question 4)
- **Idempotence:** marker `recap.built_through` written last; rows by `insertOnce`; `run()` serialised through `_tail`; tests for two concurrent runs, a lost marker (keeps `seen_at`), later transactions. Good.
- **Start-up cost:** runs inside `resumeJobsProvider` after the first frame. After the marker, `run()` is one settings read, but `runningQualifies()` loads all rows of the running cycle on **every** resume (m-9).
- **Hidden accounts / internal transfers:** out via `loadRows` and `daysWithData`. Per currency throughout; `savedBps` throws on mixed currencies.
- **Skipped cycles not caught up:** matches tech spec §3.6 ("for the period just ended"). Acceptable.
- **Notification after deletes / after the recap was seen:** see m-8. Not must-fix.
- **No amounts in the text:** title/body carry only the D-82 month name; redacted = full. Pass.
- **Kotlin channel:** `zaghlol_alert_recap` added to `NotificationChannels.IDS` and its test, matching `notificationChannelId(monthlyRecap)`. Consistent.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-8 | minor | `app/lib/features/recap/data/recap_providers.dart:56-66`; `recap_notice.dart:30-58` | The alarm for cycle N is scheduled for 09:00 of day 1 of N+1 while N qualifies. (a) If the user opens the app before 09:00 on day 1, the recap is built (and may be seen) and the 09:00 notification still fires, since nothing cancels the alarm keyed to the ended cycle. (b) If transactions are deleted in the last session of the cycle, no later resume re-checks, so the alarm fires and no recap is built (EC-82). (c) A payday change mid-cycle changes `running.key`; the old alarm is never cancelled. | FU (small): after `run()`, cancel the alert for `ended.key` when it has not fired yet (covers a and c), and call the reschedule from the `TransactionsChanged` path or the delete flow (b). |
| m-9 | minor | `app/lib/features/recap/data/recap_builder.dart` `runningQualifies` | Loads the whole running cycle on every resume to count days; Home already holds that cycle. | Reuse the cached cycle (`CycleRepository.totals` cache) or count days with one `SELECT count(DISTINCT local day)` per currency. FU. |
| m-10 | minor | `app/lib/features/recap/domain/gate.dart:6`; `notifications_settings_screen.dart:316` | `RecapGate.enabled = true` and the toggle is visible, but S-28 (T-395) does not exist yet; a build from `main` on the 1st would notify "recap ready" and open Insights with nothing to show. | Lead: do not cut a test build from `main` across a cycle start before T-395 merges, or keep the gate off until T-395. Also tell T-397 that `monthlyRecap` already exists (its scope lists it). |

---

## T-389 — Forecast UI (S-26) and entry points — APPROVED

Read in full: `forecast_screen.dart`, `forecast_bars.dart`, the entry points, the domain change.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Goldens ar/en, light/True Black, hide-amounts; RTL bars mirror | PASS (goldens on GitHub) | `forecast_golden_test`; "RTL: today sits at the right edge, LTR at the left" |
| Low day marked by colour and bold label | PASS | "ready: strip, bold label, approx, disclaimer, list" |
| Every amount "≈"; standard-Arabic disclaimer | PASS | `approx()` used for every amount; `_Disclaimer` in ready and in every `_Message` (empty/error) |
| RTL/LTR, no `double` money, nothing sent | PASS | doubles only at the fl_chart boundary (`forecast_bars.dart:3`) |
| analyze / format / tests | PASS | |

### Review (question 5)
- **"Warn me below" takes effect immediately:** the dialog writes the setting; `forecastWarnBelowProvider` is a `StreamProvider` over `repo.watch(...)`, and `forecastProvider` awaits `ref.watch(forecastWarnBelowProvider(code).future)`, so a new value rebuilds the forecast (Riverpod 3). The screen tests override `forecastProvider`, so this path is not proven by a test (m-11).
- **Exhaustive `ForecastOutcome` switch:** yes, including the nested `ForecastEmptyReason` switch (no default).
- **Overdue rows:** "Overdue since {date}", calm warning text, hint; overdue item placed on today; test "an overdue due says overdue, once, calmly".
- **Hide-amounts:** test "hidden amounts: no digits in any amount"; the dialog opens empty in hide mode, so no amount leaks.
- **Missing pieces:** card-filter line — minor (UX says the screen follows the card filter only via `accountIds`, which the key supports; the line saying so is missing; FU). Payday button in empty states — minor (the "no start" text tells the user what is needed; add the action in T-401 or a follow-up). Banner keyed on `currentPace` instead of a 14-day check — minor: `currentPace` is exactly the domain's "not enough history" outcome (A-75), so the banner shows in the right cases; a separate 14-day rule would duplicate the domain's decision.

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-11 | minor | `app/test/features/forecast/presentation/forecast_screen_test.dart:247-282` | No test that a saved threshold changes the shown forecast (tests stop at the settings write; `forecastProvider` is overridden). | One provider test: write `forecast.warn_below.egp`, read `forecastProvider` again, warning day changes. FU. |
| m-12 | minor | S-26 | Card-filter line and payday button in empty states missing (see above). | FU. |
| n-3 | nit | `app/test/features/forecast/presentation/forecast_screen_test.dart:290` | `greaterThanOrEqualTo(0)` asserts nothing. | Use `ZSpacing.minTarget`. |

---

## T-393 — Home next-due strip, streak card, hero line; FU-505 / FU-509 — APPROVED

Read in full: `home_plan_providers.dart`, `home_plan_cards.dart`, Home hooks, `streak_providers.dart`, `streak_close_job.dart` diff, `goals_repository.countedTxnIds`.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Home goldens unchanged when neither element applies | PASS (goldens on GitHub) | `home_golden_test` baselines unchanged in the diff; "nothing due and streak off: neither shows" |
| Hide-amounts masks the strip amount | PASS | "hide amounts masks the strip amount" |
| Home first-frame benchmark not slower | NOT VERIFIED HERE | new providers are not awaited by `homeModelProvider` and start after `_HomeBody` has data; needs the benchmark result from CI |
| RTL/LTR, no `double`, nothing sent | PASS | "ar: strip and streak use Arabic-Indic digits"; integer money |
| analyze / format / tests | PASS | |

### Review (question 6)
- **First frame:** `homeAfterGoalsProvider`, `homeNextDueProvider`, `homeStreakProvider` are watched in `_HomeBody` (which only builds once the model has data) and read with `.value`; none blocks the hero. But `homeNextDueProvider` awaits the **full forecast** whenever a due falls within 7 days, only to learn whether the forecast is switched off (m-13).
- **Streak never guilt-trips:** neutral missed-day dot (no warning colour), "A new run starts today" for zero, no "best" pressure; copy checked in both ARBs.
- **"Show my streak" switch:** `Settings.streakShow` is honoured by `homeStreakProvider`, but the Preferences row is T-397's scope (S-72 "Show my streak"), so not a T-393 defect; until T-397 lands, the sheet's "Preferences" link leads to a screen without the switch (m-14).
- **FU-509 "once more" flag:** correct: Dart is single-threaded, `running`/`again` live in the provider closure; calls during a run set `again` and return; the loop clears `again` before each pass, so a burst costs at most one extra run and no trigger is lost. Callers no longer wait for their own run to finish (none needs to).
- **FU-505:** `countedTxnIds()` uses `_liveRows` (live, Savings, goal currency) — the same rule as T-404's `saved`/`historyOf`. Consistent.
- **Forecast everyday exclusion still uses any `goal_entries` row** (`chart_repository.dart:335`): an entry that no longer counts (moved out of Savings, other currency) still leaves the spend out of the everyday average, while streak and goals now count it. Effect: everyday figure slightly low after such an edit. Minor (m-15).

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-13 | minor | `app/lib/features/home/application/home_plan_providers.dart:48-55` | Computes the whole forecast just to check `ForecastEmptyReason.disabled`; a forecast error also hides the strip. | Check `ForecastGate.enabled` directly and drop the forecast read. |
| m-14 | minor | `app/lib/features/home/presentation/home_plan_cards.dart:282,300` | Sheet title is the Preferences switch label ("Show my streak on Home") while the body explains the rule; the link opens Preferences, where the switch does not exist until T-397. | Use a rule title (e.g. `homeStreakExplain` heading); make sure T-397 adds the row before release. |
| m-15 | minor | `app/lib/features/insights/data/chart_repository.dart:335` | Old goal exclusion (any entry) vs the live rule used by streak/goals. | Same live join (`category_id = sys:savings AND currency = goal currency AND deleted_at IS NULL`) in the `NOT EXISTS`. FU. |

---

## Cross-task (question 7)

- **Merge resolution in `goals_repository.dart`:** both `countedEntriesOfAll()` (T-399) and `countedTxnIds()` (T-393) are thin wrappers over the same `_liveRows()`; `entriesNetInCycle` (T-394) also uses `_liveRows()`. No clash; one rule for export, streak and recap.
- **Fee direction vs recap / streak / forecast:** recap and streak use `aggregateCycle` (fee counts as spend), forecast uses `_spendCond` (fee counts). A marked row keeps counting in all three, except through the cash cover (M-1). Recap's top-merchant list uses `expense` only, so a marked fee no longer counts as a merchant visit — correct.
- **T-394 vs T-397:** `NotificationType.monthlyRecap`, its toggle and channel now exist; T-397's brief must not re-add them.
- **T-393 strip vs T-389 forecast:** the strip reads `upcomingDuesProvider` (same as Coming up) and opens S-26 for the same currency. Consistent.

---

## Fix-round brief (by lane)

| Lane | Task | Findings | Size |
|------|------|----------|------|
| U/A (fees data + S-12) | T-391 | **M-1**: eligibility rule in `TransactionsDao.markAsFee` + the S-12 menu condition (posted, not internal, not cash account, not `sys:cash`, no offset link/split); publish `TransactionsChanged` after mark/unmark; replace the vacuous `spend()` in `fees_repository_test.dart` with `CycleRepository`/`ChartRepository` figures; two new cases (cash payment, cash withdrawal). Optional same pass: m-4, m-5, n-1. | ~40–70 lines incl. tests → over the 30-line Lead-check limit: one delta-only Sonnet re-review |

Follow-ups (not blocking): m-1 (PO: marked fee category), m-2/m-3 (note tombstone), m-6 (FR-FEE-07 filter, rule), m-7 (CSV goals partial save message), m-8/m-9/m-10 (recap alarm cancel, cost, gate until T-395), m-11/m-12 (forecast tests, card line, payday button), m-13/m-14/m-15 (Home strip, sheet title, everyday exclusion), nits.

## Test run

Focused suites: 4027 passed, 1 skipped, 0 failed (17:53 wall time; no timing flakes this run). Mascot + goals: 213 passed. Domain: 698 passed.

## Delta re-review (fix round)

Scope: `git diff 6385b310..bf9cf2c9 -- app/lib app/test` (merge of `fix/m10-4-fees`). Ran `flutter test --exclude-tags golden,benchmark test/features/fees test/features/transactions test/ingestion test/core/db`: all passed (1454 tests).

**M-1: CLOSED. T-391 verdict: APPROVED.**

Checked:
- One rule: `feeMarkableWhere` (`app/lib/core/db/fee_mark_sql.dart`) is used by the DAO's guarded `UPDATE ... AS t` (`transactions_dao.dart` `markAsFee`) and by `isFeeMarkable`, which backs `feeMarkableProvider` and the S-12 menu. The rule covers all of: posted, live, non-internal, not `sys:cash`, not on a cash account, no transfer pair, no offset link, no split.
- Schema: `accounts.kind`, `transfer_pairs.out_txn_id/in_txn_id`, `offset_links.expense_txn_id/source_txn_id` and `split_participants.expense_txn_id` all exist in `app_schema.g.dart`. Alias `t` is right in both uses (`UPDATE transactions AS t`, `FROM transactions t`). The guard is in SQL, so a stale menu cannot bypass it.
- A refusal returns 0 rows, so `markAsFee` returns false. `fee_actions.dart` `_finish` then shows `commonErrorSaveFailed`, not the success text. `_publish` runs only when `ok`, so a refusal publishes no `TransactionsChanged`. Mark and unmark both publish through `transactionsChangedFor`.
- `setFeeType` now has `deleted_at IS NULL`.
- Menu: `feeMarkableProvider` is a `FutureProvider.autoDispose.family` read with `.value == true`. While loading, the item is simply absent. It is not awaited in `build`, so the detail screen's first paint is not blocked. It re-evaluates on `feesVersionProvider` (bumped by `TransactionsChanged`), and the popup is built on tap, so there is no visible flicker.
- Tests use real `CycleRepository` and `ChartRepository` figures (`fees_repository_test.dart`: spend and cash cover identical after mark and unmark; refusal cases; publish test).

New findings:
- **minor** `app/lib/core/db/daos/transactions_dao.dart:146` (`unmarkFee`): it accepts any live `fee` row, including a parser-made one (an FX or exchange fee, a fee note row). The row becomes an uncategorised `expense`, so spend totals are unchanged because both directions count as spend. It does leave the row eligible for the expense-only readers (cash cover, status matcher, offset links). If the row was on a cash account, `feeMarkableWhere` then refuses the re-mark, so the user cannot undo it. It is the user's explicit "Not a fee" action on a row shown as a fee, and no money total moves, so I rate it minor and not a blocker. Follow-up: restrict `unmarkFee` to rows with `is_user_verified = 1` and `source` equal to the user's mark, or re-run the same eligibility check before turning a row back into an `expense`.
- **nit** A refused mark shows the generic "save failed" text. That is acceptable, because the menu normally hides the item.

No blocker or major remains.

## Lead delta check (2026-12-04)

- M-1 (T-391, `fix/m10-4-fees` 2f0f19b6, +274/-44 with tests): closed by the delta re-review above; the builder showed five new tests red against the old predicate and event code. Lead read `fee_mark_sql.dart`.
- Merge conflict resolved by the Lead in `goals_repository.dart` (T-399 `countedEntriesOfAll` and T-393 `countedTxnIds` both kept); the reviewer confirmed both go through `_liveRows`.
- Merged tree: format, analyze and lints clean; focused suites 1371 passed (before the fix), reviewer 4027 passed; fix suites 1454 passed.
- Minors and nits: FU-513…FU-524 in `docs/implementation-status.md`. Two PO asks open (three CSV files; move a marked fee to `sys:fees`).

**Batch verdict: APPROVED** (T-389, T-391, T-393, T-394, T-399).
