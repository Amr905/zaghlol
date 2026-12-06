# Batch review M11-1 (`batch/2026-12-06-m11-1`)

Reviewer: code-reviewer (Opus). Diff `origin/main...origin/batch/2026-12-06-m11-1`, generated l10n and PNGs skipped.
Checks run here: `dart test --exclude-tags golden,benchmark` in `zaghlol_domain` (738 pass) and `zaghlol_parsing` (2338 pass); app tests in insights, ask, forecast, goals, home, budget, core/l10n, core/db, privacy (2240 pass, 1 skipped); `dart format --set-exit-if-changed` clean; `flutter analyze` on insights + ask clean; `flutter gen-l10n` produces no diff. I also ran a 45-phrase probe through the parser on `main` and on the batch (results under T-408).

| Task | Verdict |
|---|---|
| T-407 | APPROVED |
| T-408 | APPROVED (2 minors to fix in the fix round; both small) |
| T-409 | APPROVED |
| T-410 | APPROVED |
| T-411 | APPROVED |

No blocker, no major.

## T-407 (C3, domain)
AC to test map: changeBp parity / rounding / negative / zero (`compare_rules_test.dart`), compareChange, groupForCompare identity and Other consistency, headline (flat / threshold on the larger total / never Other), pace and top-day (`ask_insight_rules_test.dart`), `cycleNamed` (`cycle_label_test.dart`). All present.

- **changeBp parity: yes.** `chart_rules.dart:22` now forwards. Old: `mulDivRound(current-base, 10000, |base|)` = `(|a|*10000 + c~/2) ~/ c`, sign from `a`. New: `roundDiv(|diff|*10000, |then|, halfAwayFromZero)` = `rem*2 >= d` rounding, sign from `diff`. For odd `d`, `rem + (d-1)/2 >= d` iff `rem >= (d+1)/2` iff `2*rem >= d`; same for even. The test copy `_oldDeltaBp` (compare_rules_test.dart:7) is the old body line for line (only `current - base` is native int there and BigInt in the new code; they differ only beyond 2^63, outside any real amount). Negative bases divide by `|then|`, tiny bases and 0 (null stays in the `deltaBp` forwarder, `changeBp` throws) match. Every existing caller (`ask_engine.dart:295`, `plan_executor.dart:321`, charts) goes through the forwarder, so figures are unchanged. No `double` anywhere in the new domain files (all int/BigInt).
- **"new" at >= 1000 %:** `compareNewFromBp = 100000`, `bp.abs() >= ` gives `isNew` with null bp; `then <= 0 && now > 0` is `isNew`; `now <= 0 < then` is `gone` -10000. Matches tech spec §2.4.
- **±3 % band:** `paceState` compares the rounded bp (`>= 300` faster, `<= -300` slower). So a true 2.995 % rounds to 300 and reads "faster". Matches the spec text ("bp >= +300"); nit only.
- **"Changed most":** `headline` skips `id == null` (Other); '' can win; tie by larger now then id. Rule `|Δ|*1000 >= 10 * max(totalNow,totalThen)` plus `isNew || |bp| >= minBp`: right against §2.4. EC-85 (tiny totals) is covered by the larger-total rule; no separate tiny-previous guard is needed, agreed.
- Minor `compare_rules.dart` headline (`if (totalNow <= 0) return flat`): with P total 0 and a large C total, the result is `flat`, and the UX flat line reads "close to {compared}", which is false there. The tech spec text ("keeps EC-84/85 sane when P's total is tiny or 0") allows a `changed`/gone headline; the builder chose flat and pinned it in a test (`P total 0 is flat (EC-84)`). Decide in T-412 (the UI should show the "no spend in P" state, not the flat line); no change needed in the domain if so.
- Nit: `paceDrivers` uses `delta * 100 < spent` on native ints; fine for realistic sums.
- `cycleNamed` public, Ask uses it (`ask_period.dart`), behaviour identical.

## T-408 (C3, Ask grammar)
AC to test map: new phrases per intent, regression table (16 phrases), suppression, FU-529 m-2 and m-3 pins, plus the existing 300-row fixture test still green. Enum values appended at the end (`ask_types.dart`; tie-break uses the index): confirmed.

Stop-gap: `ask_engine.dart:196` returns `AskNoDataAnswer(intent, unavailable)`, not `AskFallbackAnswer`; `LlmAskFlow` only goes online for `AskFallbackAnswer` (`llm_ask_flow.dart:221`). Confirmed: the three new intents never reach the helper.

Probe on `main` vs batch (differences only):
- «ماشي ازاي», «وتيره الصرف», «pace», «هيفضل كام», «هيفضل في CIB كام», «اكتر يوم», «which day was my most expensive»: unrecognized or biggestExpense before, new intents now (intended).
- «اكتر يوم صرفت فيه» and the Carrefour variants: `spend` (a month total, a wrong answer) before, `topSpendDay` now. Better.
- «am I spending faster than last month»: `comparePeriods` before, `paceDrivers` now (the suppression table zeroes compare). «صرفت اكتر من الشهر اللي فات» stays `comparePeriods`.
- «اقل يوم صرفت فيه»: `tightestDay` before, unrecognized now (m-2, intended). «اقل يوم» alone and «اضيق يوم» stay `tightestDay`.
- All 16 regression phrases keep their intent; no phrase that went to a local intent now falls to the helper except the goal case below.

Findings:
- **minor** `ask_parser.dart:136-143` (m-3). «فاضل كام للسفر» / «فاضل كام في السفر» with a goal and a category both named «سفر»: before `goalLeft`; now `AskUnrecognized(noIntent)`, so `AskFallbackAnswer`, which the online helper may take if the user enabled it. There is no "left in a category" intent, so the PO rule ("category unless a goal word") can only end in "don't understand". This is acceptable for the batch (the helper path is opt-in) but is a privacy regression for that phrase and a worse answer than before. Follow-up, not a fix-round item: either a `categoryLeft` answer (budget left in the category, the engine has `categoryBudgets`) or a local hint "say 'هدف السفر'". Same-name goal and category is rare.
- **minor** `ask_grammar.dart` monthEndLeft cues `لحد القبض` (40), `اخر الشهر` (40): a cue that doesn't win still marks its tokens `consumed`, which defeats the unknownTarget guard. «معايا كام لحد القبض» was unrecognized (unknownTarget) and is now `accountBalance`, i.e. the current balance in answer to a question about what remains until payday. Fix: weak monthEndLeft cues (< `suppressMinScore`) should not consume tokens, or drop the two 40-weight payday/month-end cues to cues that need a "left" word. About 10 lines plus a test.
- **minor (process)** The three intents ship ungated (spec §6) with the "can't answer that yet" stop-gap until T-415. Phrases that used to get a (rough) answer, «am I spending faster…» and «اكتر يوم صرفت فيه», now get the stop-gap. Fine if M11-2 lands before a release; the Lead should not cut a release between the two batches.
- nit: «اكتر يوم فاضل فيه فلوس» now `topSpendDay` (it was unrecognized). Ignore.

**«فاضل كام للسفر» with a goal and a category both named «سفر»:** returns `AskUnrecognized(noIntent)` (fallback chips, helper-eligible). Pinned by the test only as "not goalLeft". See the first finding.

## T-409 (C3, chart repository)
AC to test map: counted-SQL text pin (`counted_spend_sql_test.dart`), figures pin (`chart_figures_pin_test.dart`), merchantTotals / noPlaceTotal / currenciesWithActivity / memo / FU-522 / gate (`chart_plus_queries_test.dart`). All present and green.

- **Figures:** the pin shows every line equal to `main` except `slice`-aligned `scoped dining` 9200 (was 6200). Right against FR-CHT-17 and tech spec §3.2 / §9 #8: the cash cover is added back to the payment's category in the donut, and header, slice and places now agree (places + noPlace = 9200 in the test at line 116). `sys:cash` correctly keeps 5000 (spec: `!= 'sys:cash'`).
- **Gate off, visible changes** (rate minor; the spec says read-model fixes are not gated): the in-category value reaches `drillTotalsProvider` (`chart_drill.dart:133`, the drill header and its previous-period figure) and the online-helper plan executor (`plan_executor.dart:182, 660`: "spent in category" and "budget left in category"). Only differs when a category holds a payment that was covered by cash. Follow-up for T-412/T-413: confirm the Budget screen's category "spent" uses the same value as plan_executor `_budgetLeft` (line 660), otherwise the helper and the Budget screen disagree for such categories.
- **FU-522 / forecast test edit: legitimate.** The new SQL (`chart_repository.dart:339-347`) copies `GoalsRepository._liveRows` (`category_id = sys:savings AND currency = goal.currency`; deleted txns are already out via `_spend`). The old test's `goal-save` row was never in Savings, which the live rule says still counts, so the builder moved it into Savings to keep testing the exclusion. The negative cases (moved out of Savings, removed entry, other currency) are in `chart_plus_queries_test.dart:326+`. This does change the existing forecast "everyday" figure for users with such rows, intended by FU-522. Nit: the literal `'sys:savings'` could use `systemCategoryId('savings')`.
- **minor** `chart_plus_queries_test.dart:242-292` (EXPLAIN): it builds its own `SELECT t.merchant_norm, sum(t.amount_minor)` over the shared fragments, not the repository's statements (net value, `_linked` subquery, the `GROUP BY ... g` CASE). It proves the shared WHERE clause is index-able and nothing about the real queries. Weak, but the spec puts the real benchmark in the verification task (§7); ask that task to run EXPLAIN on the executed SQL (e.g. a Drift `QueryInterceptor`).
- nit: unscoped-uncategorised `merchantTotals(uncategorised: true)` uses `_catValue`, while `scopedSpend(includeUncategorized)` keeps `_netSpend`; they differ only when a NULL-category payment has a cash cover. Align in T-413.
- Memoisation: new keys (`merchTotals`, `noPlace`) include the scope; `topMerchants` / `otherMerchants` wrap `merchantTotals` unscoped with the same rows as before. `currenciesWithActivity` already existed (kept).

## T-410 (C1, 55 ARB keys)
Checked by script (en and ar parsed as JSON, compared to UX §7 and to `main`):
- 55 new keys in both files, the same set, names equal UX §7 (#1-#55); no existing key changed or removed in either file (diff has no removed lines); `flutter gen-l10n` clean and `test/core/l10n` green.
- Placeholder names and types identical in en and ar for all 55; every ICU variable used is declared and every declared one is used. Plural keys use `int count` as selector and `String` for displayed numbers (`insightsCatPageAllTxns`, `insightsThinNeedPlaces`, `insightsThinProgress*`, `insightsCharts{Txns,Places}Count`), the repo convention.
- Select keys have an `other` branch: `SameLastYear` (other = same time), `Change` (other = no change; `newItem` because `new` is a Dart keyword), `LineMain` (other = down), `LineRest` (other = close), `chatAnswerPace*` (other = on pace), `chatAnswerMonthEnd` (other = short). The descriptions document the accepted values.
- Arabic plurals: NeedPlaces one/two/few/other, Progress* two/few/other, Txns/PlacesCount one/two/few/other, `insightsCatPageAllTxns` one/other only (as the UX table; counts 2 and 0 read fine with "كل حركات … (n)"). The `two` forms «من حركتين / شهرين / مكانين» are correct Arabic and read right with the `{have}` kept. `many` (11-99) falls to `other` with the singular noun, which is the correct Arabic form. Nit: Progress* have no `one` (need = 1 gives «٠ من ١ حركة»); acceptable.
- `chatAnswerTopSpendDay` uses «وأكبر جزء منه على» / "the biggest share on" (tech spec §9 #4). Arabic says «شهر», never «دورة» (checked all new strings); English says "month".
- Note for M11-2: a `select` silently takes `other` for a misspelt argument, so UI code must pass exactly `up|down|newItem|gone|other` etc.; add a tiny test per use.
No findings.

## T-411 (Docs, mockups)
- 17 PNGs present (6 artboards, ar light/dark + en light, plus the hidden-amounts variant), source script, css, README. README "Section 8 row by row" has 17 rows and matches UX §8's 17 rows. Arithmetic in the sample world checks: 5,184 vs 4,800 = +8 %; 12,000/30 x 12 = 4,800; 2,070/6,677 = 31 %; 2,070/24 = 86; 760/16 = 47.50, x 2 x 4 = 380; places 760+330+260+210+170+190+150 = 2,070; Bills 1,200 vs 915 = +31 %, +285.
- Looked at `01-...-ar-light` and `02-...-en-light`: RTL order, ghost bars dashed (not apricot), spending in ink, chip row 48 dp, "Other"/«تانية» and "No place name" row present, one mascot per screen. No findings.

## Cross-task answers
- **Gate off vs `main`:** the app behaves as on `main` except (a) the T-408 grammar changes above, (b) the in-category value in the drill header and helper plan executor, (c) FU-522 in the forecast "everyday" figure and the Home/Charts everyday spend that uses `dailyEverydaySpend`. `ChartsPlusGate.enabled = false`; `chartsPlusEnabledProvider` exists for tests. No UI file reads the gate yet.
- **For M11-2 builders:** public domain types `PaceResult`, `PaceState`, `paceBandBp`, `PaceDriver`, `paceDrivers`, `topSpendDay`, `topCategoryOfDay`, `CompareTrend`, `compareChange`, `CompareGroup`, `groupForCompare`, `CompareHeadline` (`HeadlineKind`, `RestTrend`), `headline`, `meanMinor`, `changeBp`, `cycleNamed`, all exported from `zaghlol_domain`. Repository: `merchantTotals(p, f, {categoryId, uncategorised})`, `noPlaceTotal(...)`, shared fragments in `insights/data/counted_spend_sql.dart`, `currenciesWithActivity(ChartPeriod, {accountIds})` already existed. `headline` returns flat when P's total is 0 (see T-407). Weak cues in the grammar currently consume tokens (see T-408).

## Fix-round brief (by lane)
Nothing is blocking or major, so a fix round is optional. If the Lead wants one before merge:
- **Parsing lane (T-408), about 15 lines + 1 test:** stop low-weight (< `suppressMinScore`) non-winning cues of `monthEndLeft` from marking tokens consumed, or require a "left"/"will have" word for «لحد القبض» / «اخر الشهر». Test: «معايا كام لحد القبض» stays unrecognized (or goes to the intended intent) on the batch.
- **Follow-ups (no fix agent):** FU for a `categoryLeft` answer or a local hint for «فاضل كام للسفر» (T-415 or later); FU: EXPLAIN on executed SQL in the verification task; FU: check plan_executor category budget-left against the Budget screen (T-413); FU: align the uncategorised value rule in T-413; T-412 to handle P total 0 (UI state, not the flat line).

## Lead delta check (2026-12-06)

- Optional parsing fix taken (`fix/m11-1-grammar` 5328fb49, 11 lib lines + 11 test lines): cues of an intent that loses below the floor (`minIntentScore`) no longer count as consumed for the unknown-target guard, so «معايا كام لحد القبض» is unrecognised again as on `main`. Lead read the delta; the builder showed the new test red with the lib change stashed; whole parsing suite 2351 passed.
- T-410 (C1) history: the Haiku builder left out three select keys and typed displayed numbers as `int`; a Sonnet builder restored the convention and added `charts_plus_strings_test.dart`; the Lead added the three select keys with `other` branches and set `chatAnswerTopSpendDay` to the PO-approved wording (tech spec §9 #4).
- Minors: FU-538…FU-544 in `docs/implementation-status.md`.

**Batch verdict: APPROVED** (T-407, T-408, T-409, T-410, T-411).
