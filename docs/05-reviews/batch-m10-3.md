# Batch review — M10-3 (`batch/2026-12-04-m10-3`)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers security / data safety for T-390 and T-404) |
| Date | 2026-12-04 |
| Diff | `git diff origin/main...origin/batch/2026-12-04-m10-3` (head `df115478`) |
| Tasks | T-387 (C2 UI), T-390 (C4 ingestion), T-404 (C4 goals math), T-392 (C3 streak), T-405 (C3 forecast) |

## Verdicts

| Task | Verdict | Blocking findings |
|------|---------|-------------------|
| T-387 | **CHANGES_REQUESTED** | M-1 "Put towards a goal" on every expense (re-categorises any purchase to Savings); M-2 goal history shows stored copies, not the live figures T-404 introduced |
| T-390 | APPROVED | none (security: no High/Medium) |
| T-404 | APPROVED | none (security: no High/Medium); the UI half of its rules is M-2 under T-387 |
| T-392 | **CHANGES_REQUESTED** | M-3 the 7-day recompute re-judges past days against today's budget and set-aside (BR-STK-01 "as it stood at the start of the day") |
| T-405 | APPROVED | none |

## Checks run (this worktree)

| Check | Result |
|-------|--------|
| `flutter gen-l10n` | no diff: generated l10n files match the ARB files |
| `flutter analyze` (app) | clean |
| `packages/zaghlol_domain` `dart test --exclude-tags golden,benchmark` | 698 passed |
| `packages/zaghlol_parsing` `dart test --exclude-tags golden,benchmark` | 2325 passed |
| `app` focused suites (list from the Lead) `--exclude-tags golden,benchmark` | 3191 passed, 1 skipped (no failures; timing tests passed this run) |
| T-390 mutation: drop the `return` after the included-fee note in `_insertFee` | 7 tests fail, including all three negative proofs (proofs go red; restored afterwards) |

Goldens (`goals_golden_test.dart`) not run here (no baselines; app-regen generates them).

---

## T-387 — Goals UI (S-47, S-48, S-49, S-40 block, S-12 action) — CHANGES_REQUESTED

Read in full: every file under `app/lib/features/goals/presentation/`, the S-12, S-40 and navigation hooks.

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Widget + golden tests ar/en, light + True Black, hide-amounts | PASS (goldens pending CI baselines) | `goals_ui_test.dart` groups per locale; `goals_golden_test.dart` over `goldenVariants`, all with `****` |
| Validation per S-49 | PASS | `S-49 form` group: save disabled, 30-char name, zero target, name taken |
| Touch targets ≥ 48 dp | PARTIAL | only `goals-add` / `goals-menu` on S-47 are measured; code uses `ZSpacing.minTarget` / `minTileHeight` everywhere I looked (see m-5) |
| 130 % text | PARTIAL | only S-47 at 1.3x; S-48, S-49 and the S-12 section are not tested (m-5) |
| No hard-coded strings | PASS | all user text from ARB; `'failed'` / `'archived'` / `'deleted'` are internal sentinels (n-1) |
| RTL / LTR, no `double` money, nothing sent | PASS | `EdgeInsetsDirectional` / `AlignmentDirectional` throughout; `GoalBar` fills from start; `parseGramsToMg` is integer; `fraction` is a display ratio only; no network code |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** (money/data) | `app/lib/features/transactions/presentation/detail/transaction_detail_screen.dart:1033-1038`; `app/lib/features/goals/presentation/txn_goal_section.dart:122-128` | The "Put towards a goal" card is shown on **every expense** and transfer out. UX §1 S-12 limits it to "a transfer or in the Savings bucket". Assigning re-categorises through bulk edit (`goals_providers.dart:54`), so one tap on a café or grocery purchase moves it to Savings, marks it user-verified and takes it out of the category's spend; "Remove from goal" deletes the entry but leaves the category on Savings. This is also why the two "How Zaghlol read this" tests had to scroll: every purchase now carries the card. The S-48 picker (`goals_ui_providers.dart:173-175`) already uses the right rule. | `eligible` = `transferOut` OR (`expense` AND `categoryId == sys:savings`), the same rule as `goalTxnCandidatesProvider`. Add a widget test: a plain expense in another category shows no section. Revert the two `ensureVisible` lines if they are no longer needed (they are harmless if kept). |
| M-2 | **major** (money figure) | `app/lib/features/goals/presentation/goals_ui_providers.dart:98-128` | S-48 history reads `goal_entries` directly: a `txn` entry shows its **stored** amount and date, and entries T-404 now ignores (transaction deleted, moved out of Savings, other currency) are still listed with "+amount". After editing an assigned transaction from 500 to 800, the ring says 800 and the history says +500; after moving it back to Food, the history still lists it while saved drops. This contradicts "one figure everywhere" (BR-GOAL-01, T-404 Scope 2/3). | Build history from the same join as `GoalsRepository._liveEntries` (add a repository read that returns entry id, kind, live amount/date, txnId and whether it counts), and either hide not-counted rows or show them muted with no amount sign. Test: edit the transaction amount, history shows the new amount; move it out of Savings, the row no longer adds. |
| m-1 | minor | `app/lib/features/goals/presentation/goals_ui_providers.dart:37,66`; `goal_view.dart:98` | `buildGoalView` computes `saved` from entries only; T-404's `savedState` is not used. A linked goal would show the entry sum instead of the account balance, and a hidden linked account would not say "not counted" (D-101, UX §11.3). Latent: no UI creates a link today. | Use `repo.savedState(id)` for `saved` and carry `counted` into `GoalView`; render a "not counted" line. Before any link UI ships; FU. |
| m-2 | minor | `app/lib/features/goals/presentation/goal_form_sheet.dart:508-522, 262-277` | Editing a gold-gram goal: the "each payday" field is editable but the save path only calls `setMoneyAmounts` for money goals, so a changed grams plan is silently dropped. | Disable the planned field for gold goals in edit mode (as the target already is), or add a repository setter. |
| m-3 | minor | `app/lib/features/goals/presentation/goals_block.dart:449-456, 496-500` | S-40 block sums gold milligrams across karats into one line; S-47 `_Totals` keeps one chip per karat. UX: "one line each, never summed". | One line per karat, as `_Totals` does. |
| m-4 | minor | `app/lib/features/goals/presentation/txn_goal_section.dart:250` | `ref.read(goalsOverviewProvider.future)` on an `autoDispose` provider nothing watches on S-12, outside the `try`. If the provider is disposed while loading, the future can error and the tap does nothing (unhandled async error). | `ref.watch` it in `build` (or read the repository list inside the `try`). |
| m-5 | minor | `app/test/features/goals/presentation/goals_ui_test.dart:168-193` | 48 dp and 1.3x are tested on S-47 only. | Add 1.3x no-overflow tests for S-48, S-49 and the S-12 section, and size checks for `goal-detail-add/takeout`, history rows, `txn-goal-remove`. |
| m-6 | minor | `app/lib/features/goals/presentation/goal_detail_screen.dart:126-139, 158-183` | Gold gating covers add / take-out; the Undo of a deleted manual entry (`addGoldManual`) and the delete itself are not gated for a downgraded Free user. Not a bypass to create a gold goal (creation is gated in `goal_form_sheet.dart:194-201` and is the only creation path), but a write path on a Gold-only goal. | Disable swipe-delete on gold goals for Free users (S-47 says "stays readable"). |
| m-7 | minor | `app/lib/features/goals/presentation/goal_form_sheet.dart:27` | Goal currencies are a fixed list of 5; CLAUDE.md §2.4 says any ISO currency. | Offer the currencies the user has accounts / budgets in, plus the five; FU. |
| m-8 | minor | UX §3 | Not built: Add ▾ menu "Goal" on S-40, long-press reorder, note on put-aside, "Added to …" snackbar Undo, gold "≈ EGP" line. | Record as FU against the next goals UI task. |
| n-1 | nit | `goal_form_sheet.dart:290,301,330` | `'failed'` sentinel string mixed with `GoalWriteException` codes. | A private const. |
| n-2 | nit | `txn_goal_section.dart:244` | Remove failure reuses "We could not put it in the goal". | Own string, or a neutral "nothing changed" one. |

### Answers for the Lead (Q1, Q2)
- **Typed refusals:** every repository call in the goals UI is inside `try … on Object` and ends in one calm string (`money_goalDetail_failed` / `transactions_detail_goalFailed`, "nothing changed, try again"); `withdrawExceedsSaved` and `nameTaken` get their own text. `txnAlreadyAssigned`, `CurrencyMismatch`, `unitMismatch`, `txnNotEligible` and bulk-edit refusals (exchange leg) cannot crash a screen. `linkAccount*` refusals are unreachable: no UI links an account (form has no link field). The S-12 sheet only lists same-currency, non-gold, non-linked goals, so `CurrencyMismatch` / `unitMismatch` are pre-empted.
- **savedState / linked balance:** not used (m-1). Latent until a link UI exists.
- **Copy:** the money sheets are calm, no jokes; mascot lines only on S-47 / S-48 headers (behind / on track / reached), per UX.
- **Hide amounts:** every amount on S-47 (totals, chips, cards, mascot line), S-48 (ring caption, to-go, needed / planned / catch-up, history rows), the S-49 suggestion chip, the transaction picker and the S-40 block goes through `GoalFmt` (`MoneyFormat … hidden:` or `kAmountMask` for grams); semantics via `a11yAmounts`. Input fields show the typed number (allowed, with lint ignores). The S-12 chip shows no amount. PASS.
- **Gold gating:** creation of a gold-gram goal is only possible through the S-49 segment, which opens the paywall for Free (`goal_form_sheet.dart:194-201`); edit mode hides the segment. No bypass found (m-6 is a write on an existing goal, not a creation).
- **48 dp / 130 %:** code uses min targets throughout; tests only cover S-47 (m-5).
- **Q2:** every expense and transfer out gets the section (M-1). The spec limits it to transfers and Savings-bucket transactions.

---

## T-404 — Goals data rules — APPROVED

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Negative proofs: second goal refused; amount edit changes saved + daily figure; failed insert leaves category | PASS | `goals_rules_test.dart` "a second goal cannot take…", "editing the amount changes saved and the set-aside", "a failed entry insert leaves the category unchanged" (forces a PK conflict inside the transaction) |
| Linked-account rules each tested; hidden shows not counted | PASS | `linked account` group (currency, hidden, unknown, taken, balance / not counted, no balance row) |
| T-386 "one figure everywhere" still passes | PASS | `test/features/goals` suite green |
| No `double`, nothing sent, no names / amounts in logs | PASS | only `DiagCodes.goalEntryAdded` |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-9 | minor | `app/lib/features/goals/data/goals_repository.dart:180-210` | `_checkLink` accepts credit-card and BNPL accounts (and a debit card linked to an account). Their balance is a debt (≤ 0) so `savedState` floors to 0 forever; nothing breaks, but the goal is meaningless. Not required by the task; not reachable (no link UI). | Refuse `kind IN ('credit','bnpl')` and linked debit cards (`linkAccountNotEligible`) when the link UI is built; FU. |
| m-10 | minor | `app/lib/features/streak/data/streak_close_job.dart:170-173`; `app/lib/features/insights/data/chart_repository.dart:335` | "Entries follow the live transaction" is applied to saved and set-aside, but the streak spend and the forecast everyday average leave out **any** transaction with a `goal_entries` row, including one moved back out of Savings (which no longer counts for the goal). That spend then counts nowhere. Edge case. | Use the same predicate (`t.category_id = sys:savings AND t.currency = goal currency`) in both exclusions; FU. |
| m-11 | minor | `app/lib/features/goals/data/goals_repository.dart:435-441` | The one-goal check counts entries that no longer count (txn moved out of Savings), so re-assigning such a transaction to another goal is refused as `txnAlreadyAssigned` while the first goal ignores it. | Acceptable; the user removes it from the first goal. Note in the S-12 copy task. |
| n-3 | nit | `goals_repository.dart:442` | `BulkEditUseCase.apply` publishes `TransactionsChanged` after its own commit, which is inside the outer transaction here; on rollback a spurious event fires (harmless re-read). | None. |

### Security / data safety
No High / Medium. Writes are inside one `_db.transaction`; refusals are code-only; no new data leaves the phone; nothing logs names, ids or amounts.

### Answer for the Lead (Q4)
Refusing credit / BNPL links is not needed now (no link UI, harmless floor to 0); do it with the link UI (m-9). "Follow the live transaction": consistent for saved, set-aside and the Home / widget / Ask figure (all via `setAsideByCurrency`); not for the S-48 history (M-2 under T-387) and, at the edge, for the streak and forecast exclusions (m-10).

---

## T-390 — Fee type, fee notes, re-parse retyping — APPROVED

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Negative proofs: included fee never a second row; spend totals identical; replay adds no second fee | PASS | `fee_ingest_test.dart` proofs 1–3; mutation run below |
| No raw message text in logs | PASS | no new log call; `_feeText` only feeds the pure `feeTypeOf` |
| Re-parse retypes `other` rows whose raw exists | PASS | "an old `other` fee row takes the type", "a user-verified fee row keeps its type", "an fx fee row is not retyped" |
| User mark / unmark (FR-FEE-04) | NOT DONE (deferred to T-391, see Q3) | design note |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-12 | minor | `app/lib/features/ingestion/application/ingest_raw_messages.dart:2183-2203` | `_reparseFees` rewrites the note of an included fee on every examined re-parse and reports `updated` even when the note was already identical. Cheap (re-parse only looks at rows with a stale registry stamp, once per registry version), but the count of "updated" rows is inflated, and once T-391 lets the user change a note's type, the next registry bump would overwrite it. | T-391: skip the upsert when a note exists (insert-if-absent), or when the user touched it. |
| m-13 | minor | `retypeFeeRows`, `drift_ingest_store.dart:1145-1161` | Guard is `is_user_verified = 0`. Check that T-381's `TransactionsDao.setFeeType` sets `is_user_verified = 1`; otherwise a user's choice of `other` is overwritten at the next registry bump. Checked: `TransactionsDao.setFeeType` (`transactions_dao.dart:94`) does **not** set `is_user_verified`, so a user-set type would be overwritten at the next registry bump. | T-391: the user retype path must set `is_user_verified = 1` (or the retype guard must read a separate "user-set" marker). |
| m-14 | minor | design note FU-486 / registry | The new `_feeText` changes fee typing without a registry bump, so existing rows are retyped only at the next registry version. | Note in `implementation-status.md`; no code change needed. |
| n-4 | nit | `drift_ingest_store.dart:1123-1133` | `parentTxnIdOfRaw` picks `ORDER BY id LIMIT 1` for messages with several non-fee rows (exchange legs). | Fine for the current templates; comment. |

### Security / data safety
No High / Medium. Included fee: `_insertFee` upserts the note and returns before any insert, on first ingest and on the cross-channel merge path; re-parse never inserts a transaction (only `upsertFeeNote` and an `UPDATE … fee_type` on unverified, live `fee` rows). No spend query reads `fee_notes`. Nothing logs bodies. No backend traffic.

### Answer for the Lead (Q3)
- Included fee never becomes a transaction or changes spend: true on first ingest and re-parse (traced above; tests + mutation).
- `_reparseFees` "whether or not the template changed": safe and cheap. The re-parse job only examines rows whose registry stamp is stale, and `stamp()` runs first, so each row is handled once per registry version, not on every start. It never touches verified or deleted rows. The repeated note upsert is m-12.
- Deferring user mark / unmark to T-391: acceptable. It needs the S-27 / S-12 UI and a remembered-rule table that do not exist yet, and `setFeeType` already exists. T-391 must take m-12 and m-13.

---

## T-392 — Streak close job, 7-day recompute, week strip — CHANGES_REQUESTED

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Clock / zone change never counts a day twice | PASS | upsert keyed (day, currency); rows after yesterday ignored for `lastClosed`; `streak_close_job_test.dart` |
| No budget → no row | PASS | `budget.minor == 0` skip and `_firstBudgetDay` floor |
| Broken run: no notification / mascot / alert | PASS | only `markFired` for milestones; `onMilestone` not wired |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-3 | **major** | `app/lib/features/streak/data/streak_close_job.dart:123-145` | Every run re-judges the last 7 days with **today's** budget (`budgets.entries`) and the cycle's **current** set-aside. BR-STK-01: "the safe daily spend as it stood at the start of the day". Lowering the budget or adding a goal today turns kept days into missed (and breaks a run the user already saw); raising it turns missed into kept. The row already stores `limit_minor`. | For a day that already has a row, recompute only `spend` and `kept` against the **stored** limit; compute a new limit only for days being closed for the first time. Test: close a day, change the budget, run again, the day keeps its limit and verdict (unless its spend changed). |
| m-15 | minor | `streak_close_job.dart:206-221` | A first run can close up to 35 days at once and mark 7, 14 and 30 together. `onMilestone` is not wired yet, so nothing shows today, but T-393 / the notification task would get three at once. | Before wiring `onMilestone`: hand over only the highest new milestone, or seed the milestones reached by back-filled days without calling back. |
| m-16 | minor | `streak_providers.dart:67-72`, `streak_close_job.dart:84-88` | Each `TransactionsChanged` queues one more full run (reads all `recurring_occurrences` and `goal_entries`, all streak rows). A first scan emitting many events queues many runs back to back. | Coalesce: if a run is queued and not started, do not queue another. |
| m-17 | minor | `streak_providers.dart:57` | Failures recorded as `DiagCodes.resumeFailed`; triage cannot tell a streak failure from a resume failure. | Add `DiagCodes.streakCloseFailed`. |
| m-18 | minor | `streak_close_job.dart:170-173` | See m-10 (exclusion of goal-assigned rows). | — |

### Answer for the Lead (Q5)
Today's budget on past days is a BR-STK-01 breach the user can see as soon as the Home card ships; the fix is small because the limit is already stored (M-3). Fix before T-393. The 35-day first run is fine as a back-fill; the triple milestone (m-15) must be handled before `onMilestone` is wired. The reuse of `resumeFailed` is a minor (m-17).

---

## T-405 — Forecast: card dues by start, overdue dues, typed empty — APPROVED

### Acceptance criteria

| Criterion | Result | Evidence |
|-----------|--------|----------|
| Card due with balance start, not with budget-left; overdue lands on day 0; each empty reason | PASS | `forecast_repository_test.dart` new cases |
| Existing tests + 50 ms benchmark | PASS (benchmark tag excluded here; it compiles with the new type) | `forecast_benchmark_test.dart` change is the type only |
| No `double`, nothing sent, no logs | PASS | |

### Findings

| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-19 | minor | `app/lib/features/forecast/data/forecast_repository.dart:231-238` | An overdue due is moved to day 0 with no flag; the screen can only tell it from the id string. S-26 will want to say "overdue since 3 Nov". | Add `overdue` / `originalDate` to `ForecastItem` (or document that the id carries it) before T-389. |
| m-20 | minor | `chart_repository.dart:403-458` | A recurring item whose `next_due_date` stopped advancing (a cancelled subscription never marked ended) keeps one overdue charge on day 0 forever. | T-389: show overdue items with a "still owed?" affordance; or cap overdue to the last cycle. FU. |
| n-5 | nit | `forecast_repository.dart:76-80` | `nothingComing` ignores the set-aside; a start with only goals to set aside reads as "nothing coming". | Acceptable; mention in T-389. |

### Answer for the Lead (Q6)
Sound. Card dues only with the real-balance start is right because `_freshStart` excludes `credit` and `bnpl` accounts, so the debt is not already in the start; with budget-left the purchases are in the spend. Overdue: only the oldest unpaid charge per item, paid check from the oldest date, date clamped to today, id keeps the real date. `ForecastOutcome` is a clean sealed type. For S-26 (T-389): switch exhaustively on `ForecastReady` / `ForecastEmpty(reason)`; `disabled` should hide the entry points rather than show an empty state; overdue items need a flag (m-19) and an affordance for stale items (m-20).

---

## Fix-round brief (blocker / major only)

| Lane | Finding | Size |
|------|---------|------|
| UI (T-387) | M-1 eligibility on S-12 + test | small (< 30 lines) — Lead delta check |
| UI (T-387) | M-2 history from live entries + test | medium (repository read + provider) — delta re-review |
| Core (T-392) | M-3 keep stored limit on recompute + test | small — Lead delta check |

## Delta re-review (fix round)

Delta `a8798294..abbc60b0` (app/lib, app/test; goldens not read). Ran `flutter test --exclude-tags golden,benchmark test/features/goals test/features/transactions test/features/streak`: 413 passed, 0 failed.

| Finding | Verdict | Notes |
|---|---|---|
| M-1 (T-387) | CLOSED | `TxnGoalSection` now takes `direction` + `categoryId`, shows only if `goalPuttable` (transfer out, or expense in `sys:savings`) or the transaction already has a link (chip stays, so it can be removed). The picker SQL uses `goalPuttableSql` (`direction='transfer_out' OR (direction='expense' AND category_id=?2)`), which matches the Dart predicate; the redundant `direction IN (...)` clause was dropped and is implied. Test "a plain expense shows no goal section" fails on the old behaviour by reasoning (old code showed the section for every expense; the old `eligible` flag was true). Savings expense, transfer out and income cases covered. |
| M-2 (T-387) | CLOSED | `historyOf` and `_liveEntries` share `_liveRows`, so history amounts and dates are the live transaction's, and entries that no longer count are dropped. Sum of history equals `saved` (asserted in both new tests). Sorted newest first with id tiebreak, as before. Manual and withdraw entries use the stored amount (raw, same as before; sign still comes from `kind`). `goalHistoryProvider` goes through the repository, so the hide-amounts masking in the UI is untouched. |
| M-3 (T-392) | CLOSED | A day with a stored row keeps `limit_minor`; spend and kept are still recomputed and upserted. Days without a row compute the limit as before. New test shrinks the budget and adds set-aside after close, and fails on the old code (the limit would be recomputed to a different value). The existing test edit (50000 to 60000) is consistent with the fixed limit. Stored rows are read per currency, so a budget currency change only affects the new currency's rows; no money bug today. |

New findings: none. Nit (follow-up only): the new `goal_entries` history query reads `e.note` and `e.txn_id` for every row; fine, no action.

Verdicts: **T-387 APPROVED**, **T-392 APPROVED**. No blocker or major.

## Lead delta check (2026-12-04)

- M-3 (T-392, `fix/m10-3-core` 1ad7bbb4, 41 changed lines): read the production delta in `streak_close_job.dart`; a day with a row keeps `limit_minor`, days without a row compute it. The builder showed the new test red with the lib change stashed.
- M-1 / M-2 (T-387, `fix/m10-3-ui` 41f7130d): covered by the delta re-review above. Neither the builder nor the re-reviewer ran the new tests against the old code; the M-1 test uses the new `direction` / `categoryId` parameters and the M-2 tests call `historyOf`, so neither compiles against the old code.
- Merged tree: `flutter analyze` clean; goals, transactions and streak suites 413 passed.
- Minors and nits: FU-501…FU-512 in `docs/implementation-status.md`.

**Batch verdict: APPROVED** (T-387, T-390, T-392, T-404, T-405).
