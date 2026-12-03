> Batch M10-2 (branch `batch/2026-12-03-107`). Named M10-2 so it cannot collide with the other lane's batch numbers.

# Batch review — batch 107 (`batch/2026-12-03-107`)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (Opus; covers security for T-386) |
| Date | 2026-12-03 |
| Diff | `git diff origin/main...origin/batch/2026-12-03-107` (head `38b235eb`) |
| Tasks | T-384 (C3), T-386 (C4), T-388 (C3) + Lead glue `38b235eb`, T-402 (docs); T-400 (C1) Lead spot-check only |

## Verdicts

| Task | Verdict | Blocking findings |
|------|---------|-------------------|
| T-384 | APPROVED | none |
| T-386 | APPROVED | none (security: no High/Medium) |
| T-388 (+ glue `38b235eb`) | **CHANGES_REQUESTED** | M-1: the forecast's set-aside goes stale when an assigned transaction is deleted or restored (money figure) |
| T-402 | APPROVED | none |

## Checks run (this worktree)

| Check | Result |
|-------|--------|
| `packages/zaghlol_domain` `dart test` | 694 passed |
| `app`: `test/features/goals test/features/forecast test/features/budget test/features/ask test/features/widgets_bridge test/features/home/application test/features/insights test/features/recurring test/core/l10n test/core/db` | 2156 passed, 1 skipped (forecast benchmark < 50 ms at 50k rows included, passed) |
| `flutter analyze` (app) | clean |
| `dart format --set-exit-if-changed` (app/lib, app/test, domain) | 0 changed |
| `flutter gen-l10n` | no diff: the generated l10n files match the ARB files |

---

## T-386 — Goals repository; set-aside in Home, budget, Ask, widget (C4) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Home, budget screen, Ask and widget show the same figure with a goal (integration) | PASS | `goals_repository_test.dart` "one figure everywhere": `homeModelProvider`, `currentCycleOverviewProvider` (which feeds the widget and the payday sheet), `budgetScreenDataProvider`, `buildWidgetSnapshot`, `PlanExecutor` all give `(budget − spend − 150.00) ÷ days`. Weak spots in m-6. |
| Negative proofs: withdraw above saved; other currency; linked goal | PASS | "entries" and "set aside" groups (3 NEGATIVE tests, plus back-dated withdraw). |
| Deleting an assigned transaction removes its entry | PASS | Soft delete hides it, Undo brings it back, a hard purge cascades. |
| No goal name in `diag_log` | PASS (by type) | Only `DiagEvent(code:)` with no fields; `DiagEvent` cannot hold free text. No capture test (see Security). |
| ar/en, no `double`, nothing sent | PASS | No UI; integer minor units only; no network code. |
| analyze/format/tests | PASS | see Checks run |

### Answers to the Lead
- **No goals (every current user): unchanged?** Yes. `setAsideByCurrency` returns `{}` with no goal, so every caller passes `Money.zero(c)` and `safeToSpend` computes `budget − spend − 0`, the same as before. The only change is that the figure providers now also depend on `goalsRepositoryProvider` (db, bulk-edit use case, diag logger), plus two small queries each time they recompute.
- **One figure with a goal?** Yes for Home (hero and other-currency cards), the budget screen, the widget and the payday sheet (both read `currentCycleOverviewProvider`) and Ask. They all go through `readSetAside` / `setAsideByCurrency` with `schedule.cycleOn(today)`. With a card filter, Home takes off the whole set-aside, which matches BR-GOAL-01 (a set-aside does not belong to an account).
- **Updates on change?** Goal and entry writes bump `goalsDataVersionProvider` and `cycleDataVersionProvider`. A transaction delete or Undo bumps `cycleDataVersionProvider`, and each of these readers then runs the query again. **Exception:** `forecastSetAsideProvider` (M-1, under T-388). The integration test does not check that values update without a manual refresh (m-6).
- **Soft-delete join:** correct for delete, Undo and purge. It does not handle a transaction that is *re-categorised* away from Savings (EC-75, m-1), or a transaction whose amount or date is edited later: the entry keeps the snapshot it took when assigned (m-3).
- **`linkAccount` without the currency (D-98) and hidden-account (D-101) checks:** this can wait for T-387. A linked goal sets nothing aside, so the daily figure is not affected, and nothing calls `linkAccount` yet. The checks must go in the **repository**, not only the S-49 form, and must land with T-387, together with the "saved = linked balance" rule (m-2).
- **No log-capture test:** acceptable for this task. `DiagEvent` takes a `DiagCode` and typed fields only; the repository sends codes with no fields, and the exceptions carry codes (`CurrencyMismatch.toString` holds currency codes only).

### Findings
| # | Sev | File:line | Issue | Required change |
|---|-----|-----------|-------|-----------------|
| m-1 | minor | `app/lib/features/goals/data/goals_repository.dart:205-212` | EC-75: a transaction assigned to a goal and later moved out of Savings keeps its entry, so the goal's progress stays too high and the set-aside too low (the daily figure is higher than it should be). | FU: drop or ignore a `txn` entry whose transaction is no longer in `sys:savings` (join on `category_id`, or remove the entry in the category path). Owner: T-387. |
| m-2 | minor | `goals_repository.dart:170` | `linkAccount` / `createMoneyGoal(linkedAccountId:)` accept any account: other currency (D-98), hidden (D-101), credit/BNPL, or an account already linked to another goal (FR-GOAL-03 "one goal only"). `saved()` ignores the linked balance (§3.2). | FU, owner T-387: repository checks (code-only `GoalWriteException`s) and saved = the linked balance (a hidden account shows "not counted"). |
| m-3 | minor | `goals_repository.dart:340-354` | A `txn` entry copies the amount and date when it is assigned; later edits to the transaction don't reach it. | FU: read amount and date from the joined transaction in `_liveEntries`. |
| m-4 | minor | `goals_repository.dart:339` | The same transaction can be assigned to two goals (UNIQUE is per goal), so the same money counts twice. | FU: refuse a transaction already assigned to *any* goal (`txnNotEligible`), or get a PO ruling. |
| m-5 | minor | `goals_repository.dart:344-354` | The re-categorisation and the entry insert are two separate transactions. If the insert fails, the transaction stays in Savings with no entry. | FU: insert the entry first and remove it if the re-categorisation fails, or document why this is safe. |
| m-6 | minor | `app/test/features/goals/data/goals_repository_test.dart:438, 469` | The integration test deletes the goal through a separate repository and then invalidates the providers by hand, so it never shows the figure updating on its own. Ask is built by hand rather than through `planExecutorProvider`. | FU (test): change a goal through `container.read(goalsRepositoryProvider)` and re-read Home without invalidating; read Ask through `planExecutorProvider`. |
| n-1 | nit | `goals_repository.dart:154, 186` | `setMoneyAmounts` and `delete` do not raise `notFound`, and `delete` logs `goalDeleted` even when no row was removed. | Check the row count, as `editDetails` does. |
| n-2 | nit | task Scope 2 | `widget_snapshot_builder.dart` is unchanged. That is correct (the widget reads the overview, which already has the set-aside), but the scope line is now misleading. | Note it in the task file. |

### Security / privacy (C4)
| Area | Result |
|------|--------|
| Network | No new calls; `planExecutor` sends goal names nowhere (only figures for `PlanSafeSpend`). **OK** |
| Logging | Codes only (`GOAL_CREATED`, `GOAL_DELETED`, `GOAL_ENTRY_ADDED`), no fields. **OK** |
| Storage | Encrypted DB only; nothing in prefs. **OK** |
| Money | Integer `Money` everywhere; currency checked before any write (`CurrencyMismatch`). **OK** |
| Findings | Info: a test that reads `diag_log` after every operation and checks that no goal name appears would turn the type guarantee into a regression guard (FU, optional). No High/Medium/Low. |

---

## T-388 — Forecast read model (C3) + Lead glue `38b235eb` — CHANGES_REQUESTED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Stale balance → fallback and flag; paid occurrence not counted; card filter narrows accounts | PASS | `forecast_repository_test.dart` "stale balance falls back…", "a paid occurrence is not counted", "card filter narrows the accounts" (+ unknown balance, hidden/credit/cash, linked card, series vs brute-force loop). |
| Off the UI isolate; < 50 ms at 50k transactions | PASS | Drift DB isolate; `forecast_benchmark_test.dart` asserts < 50 ms (passed here). |
| ar/en, no `double`, nothing sent | PASS | No UI; no network. |
| analyze/format/tests | PASS | |

### Findings
| # | Sev | File:line | Issue | Required change |
|---|-----|-----------|-------|-----------------|
| **M-1** | **major** (money) | `app/lib/features/forecast/data/forecast_providers.dart:41-49` (glue), root cause `app/lib/features/goals/data/goals_providers.dart:69-73` | `forecastSetAsideProvider` watches only `goalsDataVersionProvider`, the schedule and today. Deleting or restoring an assigned transaction (or a backup restore, or headless writes) bumps `cycleDataVersionProvider` only. `forecastProvider` rebuilds (through `chartRepositoryProvider`) but reuses the **cached old set-aside**, so the forecast's day-0 figure no longer matches Home. The provider is not autoDispose, so the stale value lasts until a goal changes or the day turns. The rest of the glue is correct: same `paydayScheduleProvider.cycleOn(todayProvider)` cycle as `repo.load`, same currency (`Currency.of(code)`), zero for a currency with no goal. | Add `ref.watch(cycleDataVersionProvider);` in `readSetAside` (one line; every current and future reader then follows transaction changes). **Test (fails without the fix):** a `ProviderContainer` on a seeded db with a budget, a goal with planned 200.00 and an assigned transaction of 70.00. Read `forecastSetAsideProvider('EGP')` (130.00) and check it equals `currentCycleOverviewProvider`'s `budget − spend − setAside` input. Soft-delete the transaction through `BulkEditUseCase` and bump `cycleDataVersionProvider` (as the app wiring does), then re-read **without invalidating**: expect 200.00. Also expect `forecastSetAsideProvider('USD')` = 0. |
| m-7 | minor | `forecast_repository.dart:181` (via `chart_repository.dart:370`) | Card dues (`card_due`) are not in the dues, although §3.3 lists them. With a balance start this overstates the money left by the statement amount. With a budget-left start, adding them would count the card purchases twice (already in spend). | **Must be decided before T-389:** the architect adds card dues for `startSource == balances` only (or rules them out), with a test. File it in open-questions if the PO has to rule. |
| m-8 | minor | `forecast_repository.dart:190` | The `estimated` flag is never set (a variable bill uses the item's stored amount, §3.3 "mean of its last 3 charges"). | FU, owner T-389: compute the estimate and the flag, or record that S-26 puts "≈" on every amount (T-389 AC) and the per-item flag is dropped. |
| m-9 | minor | `forecast_repository.dart:157` | One counted account with no balance, or a balance older than 7 days, sends the whole start to "budget left". This follows §3.3 to the letter, but any dormant EGP account with no balance row (common for wallets) means the balance start is never used, and without a budget the forecast is null. | Follow-up, not a blocker: decide before T-389 whether accounts with no balance row ever (or not used for N days) leave the candidate set; the empty state in T-389 must cover null. |
| m-10 | minor | `chart_repository.dart:387` | Overdue unpaid dues are dropped (`d.overdue \|\| d.date < today`), so a bill already late is not in the forecast at all. | FU, T-389: count unpaid overdue dues on day 0, or say they are left out. |
| n-3 | nit | `forecast_repository.dart:171` | With a card filter, "budget left" is the overall budget minus that card's spend. This matches Home's filtered hero, but the figure reads high. | Note for T-389's footer copy. |
| n-4 | nit | task design note | It mentions a `pickStart` that does not exist (`freshBalanceStart`). | Fix the note. |

### Answer to the Lead (Q3)
Before T-389: **m-7** (card dues: decide and implement) and the null/empty-state part of **m-9**. Follow-ups: m-8 (estimated flag; T-389's "≈ everywhere" covers the screen for now), m-9's "dormant account" refinement, and m-10.

---

## T-384 — Streak and recap domain rules (C3) — APPROVED

### Acceptance criteria
| Criterion | Result | Evidence |
|-----------|--------|----------|
| Recomputing a day twice gives the same row | PASS | `streak_rules_test.dart:21` (pure functions). |
| A gap of unwritten days ends a run and is never counted | PASS | `streak_rules_test.dart:41`, `:55`. |
| A hard month never selects "best month" keys | PASS | `recap_rules_test.dart:55` (both hard triggers). |
| ar/en, no `double`, nothing sent | PASS | Pure Dart, `Money` only. |

### Answer to the Lead (Q4)
The reading is consistent with FR-RCP-05 and S-28 ("Your best month since we started"). `savedBest` needs all of these: tone good (not hard: spend ≤ income and not over budget), saved > 0, a previous best on record, and a beat of that best (`recap_rules.dart:95`). Hard months only get the neutral `*Hard` keys. The first recap ever (no previous best) gets `savedGood`, the cautious choice. The recap builder must persist the previous best only after the recap is built.

### Findings
| # | Sev | File:line | Issue | Required change |
|---|-----|-----------|-------|-----------------|
| m-11 | minor | `packages/zaghlol_domain/lib/streak/streak_rules.dart:97-108` | `lastSevenDots` ends yesterday and knows only kept/missed/none. C-39 (`plan-ahead-ux.md` §7, and the T-402 mockups) shows a week strip with **today open (dashed)** and **future** dots. | FU, owner the streak-card UI task: add `today` / `future` states, or build the strip in the UI from this plus today. |
| n-5 | nit | `streak_rules.dart` | §3.5 `limit(day)` (the figure Home showed that morning, with set-aside) is not in the domain yet. | The close-job task must use `safeToSpend(setAside: …)` with that day's set-aside, not zero. |

---

## T-402 — PLAN-AHEAD mockups (docs) — APPROVED

Looked at: `plan-01-home-setup-ar-light`, `plan-02-home-goal-question-en-light`, `plan-03-home-hidden-amounts-ar-light`, `plan-04-s26-days-ahead-ar-dark`.

| §11 point | Result |
|-----------|--------|
| One prompt card at a time | PASS: plan-01 has only the setup card; plan-02 has only the goal question. |
| Setup steps = bank messages, notifications, cards review, app lock | PASS: "2 of 4"; no payday or backup step. |
| `****` masks, eye exists (crossed when hidden) | PASS: plan-03 hero, totals, strip and Recent. |
| Period control on S-26 / S-27 | PASS (S-26 checked: «شهر المرتب ده»). |
| True Black | PASS: S-26 dark is black and surface with no green text; mint fills. |

### Findings
| # | Sev | File:line | Issue | Required change |
|---|-----|-----------|-------|-----------------|
| n-6 | nit (known) | `plan-01-*`, `plan-02-*`, `plan-03-*` hero | "after bills and goals" sits next to 314, the no-goal figure (FR-GOAL-05 example: 270). | Change the sample to 270 in `s_plan_ahead.py` and render again. |
| n-7 | nit | `docs/02-design/mockups/source/render.js:1` | The shared renderer now requires `playwright-core`, but the README's default pipeline installs `playwright`. | Fall back: `try { require('playwright') } catch { require('playwright-core') }`. |
| n-8 | nit | `mockups/plan-ahead/README.md` | Dark and English variants exist only for Home, S-26 and S-47; the task Goal says light and True Black, Arabic and English. | Record that S-27/28/48/49 are Arabic light only, or add the variants when their UI tasks start. |

---

## T-400 (C1, Lead spot-check)
Nothing found. `flutter gen-l10n` gives no diff, and the l10n tests pass.

## Follow-ups to file
m-1…m-11 and n-1…n-8 above (owners as listed). M-1 goes to the fix round.

## Lead delta check (fix round, 2026-12-03)
Fix branch `fix/batch-107` (`7592a391`), merged into the batch. 2 files, +48.
- **M-1 (T-388 + Lead glue `38b235eb`), fixed.** `readSetAside` (`goals_providers.dart`) now also watches `cycleDataVersionProvider` (1 line), so every reader of the set-aside, the forecast included, re-reads when transactions change. New test `forecastSetAsideProvider follows a transaction soft-delete` (`goals_repository_test.dart`): 130.00 → soft-delete + cycle bump, no manual invalidation → 200.00; USD reads 0. The fix agent reports it fails without the line (`Expected: <20000> Actual: <13000>`); the Lead read the diff and ran `test/features/goals` on the merged batch (passes).

**Verdict after the fix round: T-388 APPROVED.** All tasks approved. T-400 (C1): Lead spot-check — 135 keys per ARB file, generated files consistent (reviewer's `gen-l10n` gave no diff), l10n parity and no-«دورة» tests green.

Follow-ups filed: FU-490…FU-495 (`docs/implementation-status.md`).
