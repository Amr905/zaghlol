# Batch review M11-2 (charts plus: read models, Ask engine, thin state)

Branch `batch/2026-12-06-m11-2` on top of M11-1 (`git diff origin/batch/2026-12-06-m11-1...origin/batch/2026-12-06-m11-2`, head 1638dfc9). Reviewer: Opus. Tasks: T-412 C3, T-413 C3, T-414 C3, T-415 C3, T-416 C2.

Local runs (no goldens/benchmarks): `zaghlol_domain` 750 pass; `zaghlol_parsing` pass; app `insights ask transactions budget forecast home core privacy` 3191 pass, 1 skipped. Parser probe: ~65 budget / goal / category phrasings run on M11-1 and on this branch (see T-415).

| Task | Verdict | Blocker | Major | Minor | Nit |
|------|---------|---------|-------|-------|-----|
| T-412 | APPROVED | 0 | 0 | 3 | 1 |
| T-413 | APPROVED | 0 | 0 | 2 | 1 |
| T-414 | APPROVED | 0 | 0 | 3 | 1 |
| T-415 | APPROVED | 0 | 0 | 3 | 1 |
| T-416 | APPROVED | 0 | 0 | 3 | 1 |

No blocker or major in the batch. Privacy findings: none High or Medium.

---

## T-412 Chart drills list only what the chart counts — APPROVED

AC map: fixture with hidden / internal / declined / pending / external `transfer_out` / fee / 23:30 row, for category, merchant and period bar -> `test/features/transactions/data/chart_scope_drill_test.dart`; Transactions tab unchanged -> same file (tab rows pinned); no chip, clearing keeps scope -> same file (`clearAll` / `copyWith`). Ran green.

Production read: `transactions_dao.dart:325-345` adds the four shared fragments and, only when both day bounds are set, `countedDayBoundsSql` with the same +-18 h pre-filter as the charts. `:369,372` skip the direction and status lists only under `countedSpendOnly`. `txn_list_providers.dart` `chartScope` is set only in `drillFilter` (`chart_drill.dart:44`), `copyWith` and `clearAll` keep it, `txnToRepoFilter` swaps UTC range for civil days only for `chartScope` and a custom period. With `chartScope == false` every new branch is skipped: the ordinary list is unchanged (default `TxnQuery`/`TransactionFilter` values, plus the existing transaction tests pass).

- **minor** `transactions_dao.dart:8`: `core/db` now imports `features/insights/data/counted_spend_sql.dart`, so the DB layer depends on a feature. That file imports only `core/db/excluded_accounts_sql.dart`, so there is no cycle, but the direction is wrong. Required: move `counted_spend_sql.dart` to `core/db/` (one file of about 80 lines; update its importers: `chart_repository.dart`, the T-409 test, the DAO). About 15 changed lines, mechanical. Follow-up is acceptable; do it before more `core/db` code starts using the fragments.
- **minor** Count equals rows, sum does not always equal the header. For a cash-covered payment the list row shows the gross amount, while `ChartDrillHeader` takes the chart's net (cover netted) from `drillTotalsProvider` (`chart_drill.dart:~130`). It is visible only for cash-covered payments in merchant and whole-period drills (inside a category, `_catValue` already makes header = slice). Count-only meets FR-CHT-19 (its AC is the count; tech spec §9 #2 and §3.7 are about count) and the mismatch existed before this task, so it is not a defect of T-412. Record as a follow-up (FU): either show the net on such rows in a chart-scoped list, or a one-line note in the header. Not for this batch.
- **minor** Removing the period chip inside a drill keeps the chart predicate with no day bounds and no UTC range (all time, counted spend only). Acceptable: the user widened the period on purpose, the header already hides without a custom period, and the rows are still "what a chart would count". Say so in the T-412 status note; a test for "chip removed -> counted rows over all time" does not exist (add it with the follow-up).
- **minor** `TxnQuery` doc says [directions]/[statuses] "are ignored" but the type chip `expense` is still in the drill's visible chips; removing or changing it does nothing. Harmless; an M11-3 builder touching drill chips should know.
- **nit** `_dayMs` / `_maxOffsetMs` duplicate constants of the chart repository (`transactions_dao.dart:17-20`); export once with the fragments when they move.

---

## T-413 Compare periods and providers — APPROVED

AC map: 25 Oct-5 Nov, average (1,000 / +20 %; 2 months counted, 1,050 / +14 %), last-year hide rules, 29 Feb, EC-86, EC-88, FR-CHT-13, EC-90 gate on/off, setting default and restart, backup round trip, Free 5 places -> `chart_compare_periods_test.dart` (domain) and `chart_compare_providers_test.dart` (providers); all ran green.

Algebra against tech spec §2.2 (`chart_compare_periods.dart`):
- Cut to elapsed days: `cutToElapsed` = `from + elapsed - 1` capped at `c.to`, only when `r.period` is open. Correct. "previous" takes `r.previous` as `resolveAll` cut it.
- Average: one cycle (3 cycles via `schedule.before`) or one calendar month (3 calendar months back); a period counts when `firstDataDay <= c.from`, each cut; fewer than `averageMinCycles` (2) -> null. Every other kind -> null. The complete-periods rule is implicit because all candidates end before P begins. Correct. `capped` = open.
- Last year: cycle P via `cycleLabelMonth` + `cycleNamed` (null -> hidden, era change); calendar month year back; other kinds `_yearBack` (29 Feb -> 28 Feb). Hidden when `firstDataDay > c.from` or when c or its cut equals `previous` / `previousFull`. Payday change (EC-86) holds because every period is derived from the schedule and only the elapsed count crosses. Correct.
- Per currency: every query takes `ChartFilter(currency)`; sums are per item per currency; no cross-currency sum anywhere.
- Remembered choice: `chartCompareEffectiveProvider` maps an unavailable pick to the first offered option and never calls `select`, so the stored value is not overwritten. Correct. Gate off: `compareOptionsProvider` returns `[]`, effective is null, and `chartsCurrenciesProvider` returns the list as on `main` (`charts_providers.dart:~36`).
- "previous" is offered when the compared period has counted spend (`prev.hasThen`), even if "now" has none. That is right (tech spec §2.2 table, EC-90): "now" empty with "then" present is exactly the "gone" case; with neither, it is hidden.

- **minor** `chart_compare_providers.dart` `compareOptionsProvider` awaits the whole "previous" compare (both sides, all items) just to learn availability. Tech spec §7 allows it ("the query it runs anyway") and it is memoised, but on the Cards chart it runs `cardsSplit` for two periods on every period change even when the chart is not shown compared. Fine for now; watch the benchmark in the verification task.
- **minor** `chartCompareProvider` is not gated itself; only the options are. A caller (T-417/M11-3 UI) that skips `compareOptionsProvider` could query with the gate off. Say in the M11-3 brief: read options first.
- **nit** `chartCompareSettingProvider.select` swallows `Exception` only; an `Error` from the repository would escape. Matches the `charts.period` notifier; leave.

---

## T-414 Category page read model — APPROVED

AC map: Dining Nov (2,070.00 / 24 rows / 2,500.00 / left 430.00 / avg 86.25 / 31 % / six slots / line) and places adding up incl. cash cover -> `category_page_providers_test.dart`; tips one test per rule -> `category_page_rules_test.dart` (domain); left equals S-22 with rollover -> `budget_progress_for_test.dart` ("FU-540: budgetProgressFor, S-22 and the category page agree", plus the pinned S-22 figures test at `:148`); non-cycle / uncategorised / other-currency budget -> `category_page_providers_test.dart:~205-240`; archived name and EC-89 -> same file; hidden account -> same file. All green.

- **One budget source (Q4):** `budgetScreenDataProvider` and `budgetProgressFor` now share one loader, `_loadBudgetBasis` (`budget_providers_ui.dart:~70`: totals, specs, rollover carries), and both call `evaluateBudget` (S-22 inside `buildBudgetScreenData`, `budget_view.dart:121`; the page through `budgetProgressFor`, `:108`). So there is one set of inputs and one pure function, with two call sites; there is no second computation of totals, specs or carry. A test pins the S-22 rows against the map. S-22's figures are unchanged: the totals, specs and carries are the same values handed to `buildBudgetScreenData` as before (the old inline block was moved, not edited), and the pinned-figures test was written before the refactor. **minor** `budget_providers_ui.dart:97-112`: the spec said "extract from"; strictly S-22 does not call `budgetProgressFor`. Fine, but record it as "shared loader + shared pure function". Leave.
- **Tip (§3.5, `category_page_rules.dart`):** rule order 1 -> 2 -> 3 -> 4 and uncategorised-first are as specified. Rule 1 uses `sum*10000 >= 3300*slice` in BigInt; share and saving use `roundDiv` half away from zero: 760.00 x 8 / 16 = 380.00. The saving is `null` for essentials, so `bigPlace` for an essential has no saving (AC), and `placeCount` and `cut` never appear for essentials. `change` needs `previous > 0`, so `changeBp` never sees 0. Check passed. Note the tip is allowed for an essential category through `bigPlace` and `change` (spec: only the saving and the cut tip are blocked). Correct.
- **Archived:** `categoryNameProvider` selects over all rows; returns null only when there is no row. Correct.
- **Q4 "last 6 cycles":** the builder's reading ("count tile and no budget line") is half right. The tile: `isCycle` is false for `ChartPreset.last6Cycles` (kind `cycles`), so no left figure and the count tile. The line: `categoryPagePeriodsProvider` draws it when `resolved.bucketKind == cycle`, and `bucketKind` is `cycle` for `cycles` (`chart_period_selection.dart:334`), so the "last 6 cycles" preset **does** get today's budget line. That matches tech spec §3.3 ("drawn only when `bucketKind == cycle`", A-81) but contradicts the task's AC wording ("non-cycle P -> ... no line"). No test covers it (the only line-absent test uses `last3Months`). **minor** Required: add one test for `last6Cycles` pinning whichever the PO wants, and fix the builder's note. I recommend the line stays (it is six cycle bars, a cycle limit is meaningful on each), with the spec as authority.
- **minor** `category_page_providers.dart` `categoryPageFiguresProvider` and `categoryPageCountProvider` and `categoryPageTipProvider` each call `categoryDonut` for the same period: memoised in the repository, so no extra SQL; fine.
- **nit** Page providers re-resolve the selection on `todayProvider`; a page left open past midnight changes period under the user. Same as the Charts screen; ignore.

---

## T-415 Ask engine: `askResolved`, three real answers, FU-538/539 — APPROVED (privacy: no finding above Low)

AC map: pace / month end / top day figures, no-budget case, no-drivers, switch off, no payday -> `ask_chart_answers_test.dart` (1,035 lines); `askResolved` month / rolling / custom range and `compareWith` -> same file; hidden-account row changes none -> `:725`; never `AskFallbackAnswer` and through `LlmAskFlow` -> `:794-882`; `toString` -> `:936`; hide amounts and views in ar/en -> `ask_chart_answers_view_test.dart` and `:1023`. The removed T-408 stop-gap test (`ask_plan_ahead_test.dart`) is superseded by these (its five questions are now answered locally; check at `:794`). Existing `ask` / `askChip` tests untouched otherwise.

### Q1 privacy: can anything reach the online path? No.
- `LlmAskFlow` goes online only when the local answer `is AskFallbackAnswer` (`llm_ask_flow.dart:221`). `AskFallbackAnswer` is created in exactly one place, `ask_engine.dart:96`, for `AskUnrecognized`. The engine's `_dispatch` arms for the three intents (`_pace`, `_monthEnd`, `_topDay`) return only `AskPaceAnswer`, `AskMonthEndAnswer`, `AskTopSpendDayAnswer`, `AskNoDataAnswer` (empty or forecast reasons) or `_off(...)` (switch off, which is an `AskNoDataAnswer(unavailable)`). Any thrown error (unknown currency code, repository failure) is caught by `try/on Object` in `ask`, `askChip` and `askResolved` and becomes `AskUnavailableAnswer`. Gated, empty, error and unknown-currency cases all stay local.
- `askResolved` takes no text, never calls the parser, and has no `AskFallbackAnswer` path at all (`ask_engine.dart:167-195`).
- FU-538 (see below) turns an `AskUnrecognized` into `AskUnderstood`, so that phrase no longer reaches the fallback either.
- Logs / strings: `ChartAskBinding.toString` is `'ChartAskBinding(<redacted>)'`; `CategoryPageKey` prints only the code. No new log call (the source-guard privacy test passes). No backend call added; the data-boundary tests pass.
- **Low** Pre-existing and not changed here: a category or merchant with no goal word and no cue, e.g. «فاضل كام للاكل», «فاضل كام لكارفور», «فاضل كام لمطاعم», is still `AskUnrecognized` and therefore eligible for the online helper (when on and consented). Same family as FU-538 but for non-goal names. It is the existing behaviour (opt-in, redacted by the existing flow), not a regression; add to the FU list.

### Q1 FU-538 parser change (`ask_parser.dart:136-255`) — right, with one caveat
- The new branch fires only when the question would otherwise be `AskUnrecognized(noIntent)` and a goal-and-category-named word was suppressed (`goalNameIsTarget`) and a "left" word is present and a category or merchant slot exists. It cannot change any phrase that was already understood. Probe result (65 phrasings, M11-1 vs this branch): the only differences are phrases that were `AskUnrecognized` and are now `budgetRemaining` with `categoryId = sys:travel`: «فاضل كام للسفر / على السفر / في السفر / من السفر / لسفر / السفر», «باقي كام للسفر», «فاضل كام اجمع للسفر», «محتاج كام للسفر», «لسه فاضل كام عشان السفر», «فاضل لي كام للسفر», «فاضل ايه للسفر», «كام فاضل للسفر», «سفر فاضل كام», «هل فاضل للسفر», «how much (is) left for travel». Unchanged (same result on both): «فاضل كام لهدف السفر» (goalLeft), «how much is left for my travel goal» (goalLeft), «صرفت كام على السفر» (spend), «فاضل كام في الميزانية» and ten other budget phrasings (budgetRemaining, no category), «فاضل كام للهدف» (goalLeft), «فاضل كام لكارفور من الميزانية», «فاضل كام للاكل» (still unrecognised, as above). The 300-utterance fixture and the whole parsing suite pass. So it steals nothing.
- Caveat **minor** `ask_parser.dart:239-254`: «محتاج كام للسفر» and «فاضل كام اجمع للسفر» read as saving-up questions (goal-like) yet now answer "can't answer that yet" locally. Harmless (no number is wrong, nothing leaves), and PO m-3 says a shared name reads as the goal only with a goal word. Add both to the utterance fixture with the intended result so the next change sees them.
- Engine side `ask_engine.dart:483-489`: `_budget` returns the "can't answer that yet" (`_off`) when a category or merchant slot is present. **Is that acceptable?** Safe and local, but weak for a user who asked about a category. Recommended follow-up, not this batch: for a category slot answer with `budgetProgressFor` (T-414) when that category has a budget in the currency ("left X of Y"), else the existing local category spend answer; keep `_off` only for merchants. Size about 40 lines + 3 tests; best in M11-3 or a small FU task. Note this guard also means any future `budgetRemaining` with a category slot (including `askResolved` with `categoryId`, null in v1) will not get the overall budget.

### Pace answer cannot print the compared range — **minor**
`AskPaceFigure.comparedRange` is computed (`ask_engine.dart` `paceFor`) but `_pace` in `ask_answer_text.dart:~310-335` never prints it; the ARB text says "same days last month" / «نفس الأيام من الشهر اللي فات». FR-CHAT-08's AC says "against 25 Oct - 5 Nov". The wording is true for calendar months but inexact with a payday schedule (the comparison is the previous cycle's elapsed days), and `chatAnswerPaceDrivers` / `chatAnswerPaceNoBudget` cannot take a range. Required (follow-up, not blocking): add a `{range}` placeholder to those two messages in both locales (about 6 ARB lines plus 3 lines in `_pace` using `_span(f.comparedRange)`), and one test with a payday schedule.

### Money and locale
Per currency, each figure from its own queries; `Money` integer; ideal = `roundDiv(budget x elapsed, length)` BigInt half away; percentage `_pct` whole % half up from bp; digits through `_n` / `MoneyFormat` with `digits` mode; `hidden` passes to every `_money`; «≈» is in the ARB string for month end, with negative values using the "short by" branch; starting-point line reused from the forecast strings. Primary currency first via `primaryCurrency` (null while loading -> code order, **nit**). FU-544: select-case strings come from `AskCase`, so a misspelt case cannot compile quietly; good.

- **minor** `ask_providers.dart` `askPaceProvider` is a plain `FutureProvider.family`; make it `autoDispose` (T-417 reads it per chart and per currency, keys would pile up). It also lets `Currency.of(code)` throw inside the provider for an unknown code; the T-417 reader must handle `AsyncError` (chip label hidden).
- **nit** `ask_answer_text.dart:~143` payday-schedule branch no longer names a calendar month "this month" / "last month" (`sched == null` only). That is right for D-82 but changes wording of existing spend answers for users with a payday set when the period equals a calendar month; the existing tests pass, so no test pinned it. Confirm the old behaviour was not wanted.

---

## T-416 Not-enough card: preview shape and progress behind the gate — APPROVED

AC map: preview + progress for net worth 1 of 2 months, 6 of 10 transactions, no bar for `noData` / `noIncome`, real chart at `have == need` -> `chart_thin_plus_test.dart`; inflation `have` 0 with 3 non-repeating merchants and the places line -> `chart_repository_test.dart` and `chart_rules_test.dart`; preview excluded from semantics, progress one node, no ticker, reduce motion -> `chart_thin_plus_test.dart`; goldens gate on -> `chart_thin_plus_golden_test.dart` (goldens not run here; GitHub judges).

- **Gate off unchanged (Q5):** `ChartThinState` gets optional `shape` / `progress` (null by default). `ChartNotEnough` builds a progress only when `chartsPlusEnabledProvider` and passes `shape` only when `plus && chart != null`; the four v2 cards and the heatmap pass `shape: plus ? ... : null`; `chart_detail.dart:240` keeps the old `ChartMessage` when the gate is off. The `_isThin` explainer hiding returns false with the gate off. So every existing not-enough card renders as before, except the intended ungated inflation line (places instead of months).
- **Ungated fixes:** `inflationRepeatingMerchants` counts merchants with a positive price in at least two distinct months, the same rule `personalInflation` uses, and `personalInflationIndex` reports it as `have` (`chart_repository.dart:1622`). `tooFewMerchants` now uses `insightsThinNeedPlaces` (plural forms for one / two / few / other in Arabic). Correct. Note this changes the line for users with the gate off (intended, ungated).
- **Arabic form (Q5):** the ARB `two` form gives «١ من شهرين» (`insightsThinProgressMonths`, `app_ar.arb:16177`) when `need == 2`, with `few` / `other` for larger. That is better Arabic than the task's «١ من ٢ شهر» (a numeral with a dual noun is not used). Keep the ARB; change the task and design text. **nit**.
- **minor** `chart_detail.dart:~84` `_isThin` (S-21 hides the explainer while not enough) has no test. Hiding it means a user who most needs "what is this chart" while thin gets no explanation, by UX-D-26 design. Required: one widget test (gate on + thin -> no `_Explainer`; gate on + ready -> shown; gate off + thin -> shown). While the provider is loading `_isThin` is false, so the explainer appears and then disappears (a visible jump on a slow load); consider treating loading as thin.
- **minor** `chart_thin.dart` progress `Semantics.value` is `'${(p.fraction * 100).round()}%'` with Latin digits and a literal `%`, in both locales. Use `digits.render` (and the locale's percent form) or drop `value` and keep the label. Small.
- **minor** Four call sites keep `ChartThinState` with no shape or progress even with the gate on: `charts_screen.dart:130,134,138` (the three no-currency empty cards), `categories_tab.dart:130,138`. Acceptable for "no data at all" (nothing to count), but the task said every call site opts in; record as intentionally skipped in the status note.
- **nit** `ChartThinProgress.fraction` uses `double` (not money; fine). Imports were added above `package:flutter` imports in `heatmap_card.dart`, `trends_tab.dart`, `category_rows.dart`, `saved_months_chart.dart` (`dart format` leaves them); the `directives_ordering` lint passes, but tidy them.

---

## Answers to the Lead's six questions

1. **T-415 privacy:** no path to `AskFallbackAnswer` or `LlmAskFlow`'s online branch for the three answers, `askResolved` or the FU-538 phrase, in empty, gated, error or unknown-currency cases (errors become `AskUnavailableAnswer`). The parser change only turns formerly unrecognised "left for <shared goal/category name>" phrasings into `budgetRemaining`; probes show no existing phrase moves. "Can't answer that yet" is safe; better to answer from the category's budget or spend later (M11-3 or FU). The pace answer lacks the compared range: minor (needs two ARB messages). Money rules hold (per currency, integer, hidden, digits, «≈»).
2. **T-412:** count-only meets FR-CHT-19; the header-total-vs-rows difference for cash-covered payments is pre-existing, so minor, follow-up. `core/db` importing the insights fragment file is minor; moving it is one file and about 15 changed lines. Removing the period chip keeps the chart predicate over all time: acceptable. The ordinary list is unchanged (new branches all behind `chartScope` / `countedSpendOnly`; existing tests green).
3. **T-413:** all period rules match tech spec §2.2; per currency; remembered pick never overwritten; gate off gives `[]` and today's currency list. "previous" offered when the compared period has spend even if "now" has none: right.
4. **T-414:** shared loader + shared `evaluateBudget`; S-22 figures pinned and unchanged. Tip rules and rounding match §3.5; essentials get no saving / cut; archived names work. "Last 6 cycles" gets the count tile **and the budget line** in code (not "no line" as the builder says); matches the tech spec; add a test.
5. **T-416:** gate off leaves every existing card unchanged. Inflation fixes correct. The ARB «١ من شهرين» is better; change the task text. `_isThin` untested: minor. The five skipped empty cards: acceptable.
6. **Cross-task:** no semantic clash found. T-414's `categoryTrendFor` and T-416's `category_rows.dart` / `categories_providers.dart` touches merge cleanly (all suites pass on the merged tree). T-415's parser change sits beside T-408's `intentSuppresses` logic and runs only after it, on the no-intent path. M11-3 builders must know: (a) read `compareOptionsProvider` before `chartCompareProvider` (gate); (b) `askPaceProvider` can error for an unknown code and should be `autoDispose`; (c) `budgetRemaining` with a category slot answers "can't answer yet" today; (d) the drill list shows gross amounts while the drill header shows net for cash-covered payments; (e) the Categories page budget line also shows for the "last 6 cycles" preset; (f) pace text says "same days last month" without the range; (g) «فاضل كام للاكل»-type phrases are still online-eligible.

## Fix-round brief by lane

No blocker or major, so under sprint rules no fix round is needed. Small follow-ups, if the Lead wants them before M11-3:

- **Lane A (Ask), about 60 lines:** `askPaceProvider` -> `autoDispose` (1 line); add `{range}` to `chatAnswerPaceDrivers` and `chatAnswerPaceNoBudget` in both ARBs and use `_span(f.comparedRange)` in `_pace` (about 25 lines incl. one payday test); add «محتاج كام للسفر» / «فاضل كام اجمع للسفر» rows to the utterance fixture (2 lines). Optional: answer the category case of `budgetRemaining` from `budgetProgressFor` (about 40 lines + 3 tests).
- **Lane C (charts/insights), about 40 lines:** one test for `last6Cycles` on the category page; widget test for `_isThin` (3 cases); `Semantics.value` digits; update the T-416 text to «١ من شهرين».
- **Lane B (db/transactions), about 20 lines:** move `counted_spend_sql.dart` to `core/db/` and update importers; test "drill with the period chip removed".

## Lead note (2026-12-06)

- No blocker or major: no fix round. Minors and nits: FU-545…FU-552 in `docs/implementation-status.md`.
- The batch was assembled on top of the M11-1 batch head and `main` was merged in after M11-1 landed (PR #174); merges were clean.
- Gate-on goldens for the not-enough card were generated on GitHub from the merged tree.

**Batch verdict: APPROVED** (T-412, T-413, T-414, T-415, T-416).
