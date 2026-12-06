# Batch M11-4 review

Branch `batch/2026-12-06-m11-4` (on top of M11-3). Reviewer: code-reviewer (Opus). Tests run: `flutter test --exclude-tags golden,benchmark test/features/insights test/features/ask test/core` = all passed (2653). Goldens not run (no baselines yet for the gate-on goldens).

## T-420 — Compare on S-21 (C3 UI)

**Verdict: CHANGES_REQUESTED** (one major, in the shared segmented control; the rest minor/nit).

### Findings

| # | Sev | Where | Issue | Required change |
|---|-----|-------|-------|-----------------|
| 1 | major | `app/lib/core/ui/z_segmented.dart:79-85` (`_Segment` `Semantics(button, selected, label, excludeSemantics: true)`) | The node has no `onTap`, and `excludeSemantics: true` drops the `InkWell` child's tap action. A screen-reader user hears "button, selected" but the node exposes no tap action, so they cannot reliably change the comparison basis (TalkBack/VoiceOver may fall back to a synthetic touch, not guaranteed; I could not run a device). Compare is the only way to change what S-21 shows, so this is a hole for this screen. Pre-existing and shared, but T-420 is the first screen that depends on it. | Add `onTap: onTap` to that `Semantics` (1 line; the same callback the `InkWell` uses, so the haptic stays). Add a semantics test that the segment `hasAction(SemanticsAction.tap)` and that `tester.semantics.tap` calls `onChanged`. ~10 lines total. Fix in the shared widget, not locally. |
| 2 | minor | `compare_section.dart:128-170` + `chart_detail.dart:112-117,152-154` | Chip row is "exactly once" only when the compare block reaches `_loaded`. `_chipsInCompare` is true for gate loading/active, but `CompareSection` renders `afterLine` only in `_loaded`. In compare loading (skeleton, per UX §1.7 chips "not shown yet": fine), effective-basis error, `chartCompareProvider` error and `data == null` the chips are gone (before T-420 they showed whenever the chart was ready). Options error: gate = error, so chips render outside once (OK, never twice). Never shown twice anywhere; Cards passes `chips:false` and `chartAskChips` has no Cards entry, so no change there. | Either accept (UX is silent on chips in error) and note it, or render `afterLine` also in `_ErrorBlock` / null-data branches (~6 lines). No test covers chips with compare on; add one (chips once in active, once in options-error). |
| 3 | minor | `compare_section.dart:128-141` | `chartCompareEffectiveProvider` watches `chartCompareSettingProvider`; `select()` sets state at once, so the effective provider rebuilds as a reload and `.when(loading:)` (no `skipLoadingOnReload`) can show the full skeleton (control included) for a frame before the new data. `_last` only protects the `chartCompareProvider` loading branch. Old data is never shown under the new period name (the names come from the data shown), so figures stay consistent. | Use `basis.when(skipLoadingOnReload: true, ...)` (or read `.valueOrNull` when it has a value). 1-2 lines; add a pump-after-tap test that no `Skeleton` appears. |
| 4 | minor | `compare_section.dart:60-66` (`groupWithin`) | Logic is right (re-group with `maxGroups-1` so named + Other <= maxGroups; Other folds everything on both sides so the bars still sum to the totals; `headline` skips `id == null`, so "changed most" is from drawn named groups only). But no test covers the 7-group case, the sum invariant, or `maxNamed` (Free = 5) combined with 320 dp. | Add a unit test: 8 items, `maxGroups` 6 and 5 -> group count, `sum(now)`/`sum(then)` equal the map totals, Other last, headline never Other. ~25 lines. |
| 5 | minor | `chart_detail.dart:~386-406` (Cards) | On Cards & wallets the compare block sits above `GoldChartCard(showExplain:false)` with no big title / context line above the control (UX §1.1 rows 2-3: title, then control). Gate-off layout is unchanged. | Follow-up (Cards title lives in the card). Not blocking. |
| 6 | minor | `chart_format.dart:37-40` `chartPercent` (app-wide) | Arabic shows ASCII `%` ("٣١%") but the AC and mockup say «٣١٪». Not introduced by T-420, but the AC strings are in this task's tests/goldens. | Follow-up FU: render `٪` for `ar` in `chartPercent` (3 lines; touches other goldens, so do it as its own task). |
| 7 | nit | `compare_names.dart:93-96` | "your average" is lower-cased with `toLowerCase()` for en mid-sentence; works, but it's a string transform on a UI string rather than a dedicated message. | None now; add a lower-case message with the next copy pass. |
| 8 | nit | `compare_section.dart` `_Skeleton` | No 300 ms delay before the skeleton (UX §1.7). Brief flash on fast loads. | None; same as other chart skeletons in this repo. |
| 9 | minor | `chart_ask_chips` "compare" chip (T-417) | See answer 6. | See answer 6. |

No blocker. No money, privacy or hard-coded-string problem found: all amounts go through `chartMoney` / `a11yAmounts`; heights use integer minor units scaled only in the painter; no logging; every string is an l10n message (select cases via the `CompareCase` enum, tested against generated messages).

### Answers to the Lead's questions

1. **Gate off / no option / other chart:** `compareGateOf` returns `off` for all three; `chart_detail.dart` then takes the old branches (donut `DonutBody`, `summary`, `CrossAxisAlignment.center`, `MerchantsBody`, `GoldChartCard`, `ChartAskRow` outside) unchanged. The "off" tests pass. Chip row: once in off, active, options-error; absent in compare loading (spec) and in compare errors (finding 2). Never twice.
2. **Money on screen:** tooltip, pair labels and the line all derive from the same `CompareGroup` values and `compareChange`; "new" has no %, "gone" gives 100 % down, the average label says the counted months (`countedPeriods`), the open note is shown while today is inside P. `groupWithin` keeps both sides' sums; headline from named groups only (domain `headline` skips Other). Hide amounts masks tooltip, line, labels and a11y; percentages stay (tests cover this). Only gap: no test for the regroup (finding 4).
3. **Line hidden when either total is 0:** acceptable. "Nothing then" and "nothing now" have no true wording in the existing strings and the tooltip/bars carry the news (ghost-only and zero-stub cases are drawn). Needs a PO string only if the PO wants a line there; log as a copy follow-up, don't block. Buttons match UX §1.6: category -> `openCategoryPageFromCharts` (P, currency), place -> `openChartDrill` (merchant, P), card -> S-41 via `openCardDetail`; flat -> no button; Other can't be the headline so it opens nothing.
4. **Interaction / a11y:** tooltip opens on the headline item, moves on another group, closes on a second tap and outside (`TapRegion` shared with the control). Groups are `Expanded` with `minHeight/minWidth 48`; cap 6 and 5 at 320 dp via `compareMaxGroups`. Per-pair semantics label and a polite live region on the band exist. Screen-reader access to the control: confirmed from source that `ZSegmentedControl` exposes no tap action (finding 1). I rate it **major**; smallest fix is `onTap: onTap` on the segment's `Semantics` in the shared widget. The compare groups themselves do have `onTap` in `Semantics`, so they are fine.
5. **Remembered choice:** read via `chartCompareEffectiveProvider` (stored if offered, else first offered, never written back) and written only by the control through `chartCompareSettingProvider.notifier.select`. Switching shows the last loaded data (with its own names) until the new arrives, so no wrong-period labels. Possible one-frame skeleton (finding 3).
6. **"Compare" chip vs basis (FU-556):** it always asks about the previous period, which contradicts the screen when the user picked average or last year. Recommend **hide that chip when the compare block shows** (filter `ChartAskChip.compare` in `ChartAskRow` when the gate is active; ~5 lines + one test). Binding it to the basis needs new strings, so no. Do it in the fix round or as a one-liner follow-up; I rate it minor.
7. **App-wide items:** ASCII % in Arabic = minor follow-up (finding 6); "your average" lower-casing = nit; no title above Cards control = minor follow-up (finding 5); no 300 ms skeleton delay = nit.

### AC -> test check

| AC | Test (compare_section_test / places_cards / cases) | OK |
|----|------|----|
| Nov vs Oct tooltip + line + button -> S-29 | tooltip opens on changed-most (AC1); places/cards tests for the other buttons | yes |
| EC-83 / 84 / 85 / 90 | "new item", "gone item", "flat line has no button", "USD ghost bars only" | yes |
| Hide amounts | "hide amounts masks the tooltip, line and labels" | yes |
| 6 / 5 groups, >= 48 dp, label, live region | "6 groups at 360 dp, 5 at 320 dp", "group label, selected state, polite live band" | yes |
| RTL order, earlier bar at start | two RTL tests | yes |
| No danger/apricot, True Black | "True Black draws without an exception" only (no colour assertion) | partial, nit |
| No option / gate off unchanged | "gate off", "no option" | yes (goldens = GitHub) |
| Query error -> `ChartError` in block, list stays | "options error", "compare query error" | yes |
| Gate-on goldens ar/en x light/dark x 100/130 % | `compare_golden_test.dart` exists; baselines not generated here | GitHub decides |
| Chips once | none | missing (finding 2) |
| Regroup / sums | none | missing (finding 4) |

### Fix brief (one agent, lane U, on the batch branch)

1. `z_segmented.dart`: `onTap: onTap` on the segment `Semantics`; semantics test (~10 lines). **Required.**
2. `compare_section.dart`: `skipLoadingOnReload: true` on the effective basis (~2 lines + test); optionally render `afterLine` in the error / null branches (~6 lines) with a chips-once test.
3. `ChartAskRow`: hide the compare chip while the compare block shows (~5 lines + test).
4. Unit test for `groupWithin` (~25 lines).
Total about 60 lines; the Lead can delta-check item 1 alone (about 10 lines) if the rest becomes follow-ups.

## T-421

Reviewer: code-reviewer (Opus). Tests run (gate on, as merged): `flutter test --exclude-tags golden,benchmark test/features/charts_plus test/features/insights test/features/ask test/core/ui test/privacy test/app` = all passed (1342); the tests of every other `ZSegmentedControl` user (goals, transaction edit, categorization, settings, backup, export_import) = all passed (998); `charts_plus_benchmark_test --tags benchmark` = 10 passed. Goldens not run.

**Verdict: APPROVED** (no blocker, no major). Two minors and three nits below; none blocks merge or the switch-on.

### Findings

| # | Sev | Where | Issue | Required change |
|---|-----|-------|-------|-----------------|
| 1 | minor | `test/features/insights/presentation/v2/categories_tab_test.dart` (whole file pinned to gate off) | The flip removed gate-on coverage of the Categories tab for behaviour that has nothing to do with the gate. I flipped the pin to `true` locally: only 6 of 20 tests fail (first row selected / tap selects / Open transactions / trend retry / "every amount is masked" / "semantics: strip, trend and tip"); the other ~14 (title, total, count at 1.3x, every category listed, cash-covered row, uncategorized label, other currency, sort, strip segments, thin / loading / error, shell tab, Arabic digits) pass on the gate-on tab. They now run only on the old tab. Two of the six also hold gate-free checks: amounts masked in the rows and the strip, and the strip semantics (the "tip" and "trend" parts are gone). Only `entry_points_test` (row tap, 48 dp, scroll) and the goldens exercise the gate-on tab. | Default the file to gate on and pin gate off only on the 6 selection / trend / tip tests; split the masking and semantics tests so the row and strip parts run gate on. About 15 lines. Follow-up is acceptable (FU), not a merge block. |
| 2 | minor | `app/lib/features/insights/presentation/category_page/category_page_screen.dart:116-118` | `_categoryName` returns `''` while `categoryRowsProvider` has no value, so a cold entry (a place where Charts has not loaded the category rows) draws an empty title (and the header's semantics label becomes ". sub") for a frame. Every current entry (Overview, Categories tab, S-21, Ask) has the rows warm, so it is not reachable today. | Fall back to `categoryNameProvider(id)` (already used for archived) or keep the previous frame blank-free; follow-up only. |
| 3 | minor | `categories_tab.dart:170-299` vs. tab before the flip | Reachability: "Open transactions" for the selected category used to carry `previous: resolved.previous` into the drill; the S-29 button (flow a) opens the list in the page's period. One tap became three (row, page, button), as the PO approved. Nothing else was lost: tip with mascot, six-period trend with open bar and budget line, count and places are on S-29 (`category_page_screen_test`). The only gate-on gap I found is a trend-error retry on S-29: the old "trend error offers retry" has no S-29 twin (S-29 has "places error keeps the rest; retry is offered", not the trend). | Add a trend-error test on S-29 (follow-up). |
| 4 | nit | `compare_fix_m11_4_test.dart` | `_withChips` in the effective-basis ERROR branch (`compare_section.dart:~133`) is the one chips-once path with no test (data error, null data, options error, loading are covered). | Add one case (follow-up). |
| 5 | nit | `charts_plus_benchmark_test.dart` EXPLAIN | The print line of the result is the only evidence of "9 of 16"; the numbers are not asserted (sound: asserts no bare table scan, and every statement that does not SEARCH a time index matches the cash / refund-link / goal-entry regex). | None. |

### AC -> test check

| AC | Test | OK |
|----|------|----|
| Flow (a) every basis -> changed-most button -> S-29 -> "all transactions", count = rows | `charts_plus_flows_test` "flow a" (en/ar): the three bases' figures hand-computed, button label names the item, page key, `rowsOf` raw SQL count equals the button count AND the list's `items.length`, sum equals the drill total | yes |
| Flow (b) Overview row -> S-29 -> place -> drill | "flow b" (en/ar): amounts from the seed, list rows equal the SQL count | yes |
| Flow (c) chip under Top places, helper on + consented, local answer, 0 HTTP, quota unchanged, back to S-21 | "flow c" (en/ar): real flags service, consent and quota stores; pushed `AskScreen`, answer `llm == null`, `spy.requests`/`clients` zero, quota equal, `llmAskFlowProvider` never built, scroll offset kept (clamped by the 12 px) | yes |
| Flow (d) thin -> progress -> enough -> real chart | "flow d" (en/ar) | yes |
| Flow (e) hidden account in P, every basis, S-29, places, drill, 3 answers | "flow e": worlds A / B (hidden) / C (control: rows counted, figures differ) compared | yes |
| Privacy contract, allow-list unchanged | `test/privacy` passes; no allow-list file in the diff | yes |
| Accessibility (130 %, labels, hide amounts, 48 dp) on S-21, S-29, thin, S-50 | `charts_plus_a11y_test` (en/ar x 1.0/1.3; hidden; segments activate by semantics; progress value) | yes |
| Benchmarks in budgets, 3 rows in `performance-budgets.md` | see answer 5 | yes |
| Gate on; goldens green after the flip | gate is `true`; goldens are regenerated on GitHub from the merged tree | GitHub decides |
| ar / en, no `double` money, nothing new to the backend | no new network code; only `lib` changes are the 3 listed | yes |

### Answers to the Lead's questions

1. **T-420 fix round** (see the delta section). All closed. The other `ZSegmentedControl` users (goal form, transaction edit, rules tabs, language / digits / theme, backup provider and schedule, export format, Insights tabs) only gain a `tap` semantics action on the segment node (the `InkWell`'s own node was already excluded); their tests pass (998).
2. **Flows are real.** Each opens `EncryptedDb` (SQLCipher on disk through the real opener), seeds by SQL, mounts the real screens with the app's real repositories and providers (only clock, payday, gate, digits and hide-amounts are overridden). Each can fail: figures are hand-computed in the story header, counts come from independent SQL (`rowsOf`), flow e has a control world. Flow (c) / NEGATIVE PROOF 2 now goes through `llmAskFlowProvider` -> `GatewayLlmAskClient` -> `llmGatewayClientProvider` -> `backendClientProvider` -> `IoBackendTransport`; only the flags service store, the provider terms and the consent / quota state are given. After the 12 chip answers (0 requests, 0 clients, flow not built, quota kept) a typed question `sendText('blah blah zzz qqq')` builds the flow and `spy.requests` is not empty, so the spy is live. Flow (a): the button's count, the SQL count and the list's rows are the same number.
3. **Gate flip.** Gaps: (i) Categories tab, finding 1 (about 14 gate-free tests now only on the old tab); (ii) trend-error retry on S-29, finding 3. Covered gate on: row opens S-29 with currency and period, hint, 48 dp, scroll kept (`entry_points_test`); slice "See details" and Other without one; the old selection-bubble / "see the N transactions" donut tests (3 in `charts_redesign_test`) have gate-on equivalents in `entry_points_test` and flow a; `chart_detail_test` has both halves for the thin case. Lost for users: nothing beyond the approved one-tap-to-three-taps path; tip, trend, budget line and places are on S-29.
4. **Product fixes.** `z_segmented` `onTap` (same line as the fix round; the merge was clean) has a semantics test that checks the tap action and that `semantics.tap` selects. `ChartThinProgress.valueText` has one construction site (`chart_thin.dart:96-103`), renders `digits.render('60%')`, and the a11y test asserts `node.value` in en and ar at 1.0 and 1.3. Correct. The `%` sign stays ASCII in Arabic (known app-wide FU from T-420 finding 6).
5. **Benchmarks.** Tagged `@Tags(['benchmark'])`, excluded from the normal run and picked up by app-ci's perf job (`--tags benchmark`; not db-platform tagged). Run here: all 10 pass; first-frame median 167 ms (budget 1 s). Budgets match tech spec §7 with two deliberate softenings, both stated in the doc: the category page "header in the first frame" became "title waits for category rows" and the 300 ms is "all sections, cold memo". EXPLAIN on executed statements (FU-541, captured through a drift `QueryInterceptor`) is sound: it plans the real SQL with the real arguments, asserts no bare `SCAN transactions` and that every other statement matches a named exception. 9 of 16 via the cash-ledger CTE index scan: acceptable (older than CHARTS-PLUS, inside the 300 ms at 10k rows); file an FU to bound the cash ledger by period if cash rows ever grow large.
6. **Builder minors.** S-21 12 px shrink after a chip tap: minor/nit (tap outside the plot closes the tooltip; the offset is clamped, never reset; the flow asserts it). S-29 title blank on a cold entry: minor, finding 2 (unreachable today). Month-end answer only with a cycle budget: nit (the no-budget case is the engine's existing "no budget" answer; add a test in the next Ask task). Thin progress only through week pattern: nit (one construction site; the other reasons share it, and `charts_redesign` covers the month and place labels).
7. **Safe to merge with the features ON: yes.** Nothing blocks. Compare, S-29, Ask intents and thin states are covered on the real DB and on a11y; no new network surface (privacy test unchanged, spy proofs). FU-553 (consent sheet on a visible tab, device check) is not a reason to keep the gate off: the sheet appears only when the remote flag `ask_llm` is on and consent is missing, and `ChartsPlusGate` does not control that; with the flag off (the launch default) the chips answer locally. The PO should do the device check before turning `ask_llm` on, not before this merge.

## Delta re-review (T-420 fix round)

Reviewer: code-reviewer (Opus), delta only (`cada1fb0`, `8c46e2ca` and the T-421 merge `a9ae4faa`, `46aa7adf`).

**Verdict: APPROVED.** All items of the T-420 fix brief are closed.

| Item | Result |
|------|--------|
| 1 (major) segmented control tap action | `z_segmented.dart:82-84` `onTap: onTap` on the segment `Semantics`. `z_segmented_semantics_test.dart` checks `hasTapAction` for every segment and that `tester.semantics.tap` calls `onChanged` (two taps, selection follows). `compare_fix_m11_4_test` repeats it for the compare control in ar. The T-421 branch made the same one-line fix; the merge is clean (one line). Closed. |
| 2 chips in compare error / null states, never twice | `_withChips` in the effective-basis error, `chartCompareProvider` error and null-data branches (`compare_section.dart:128-163, ~228-236`); loading shows none (UX 1.7). Tests: loaded once, data error once, null once, options error once, loading none, gate off none. The effective-basis error branch has no test (finding 4, nit). Closed. |
| 3 no skeleton flash | `basis.when(skipLoadingOnReload: true, ...)` (`compare_section.dart:126`); test "switching the option keeps the old data, no skeleton". Closed. |
| 4 compare chip hidden with compare | `chart_ask_row.dart:58-68` filters `ChartAskChip.compare` when the gate is `active`; the chip is back when compare errored (test). The a11y test was updated for it (`46aa7adf`). Closed. |
| 5 `groupWithin` tests | four tests: `maxGroups - 1` regroup, both sides' sums equal the totals, `maxNamed` cap 5 at 320 dp, fits-without-Other unchanged. Closed. |

No new findings from the fix round. Lead delta check not needed.

## Lead note (2026-12-06)

- T-420 fix round (`fix/m11-4-compare` 8c46e2ca, 38 lib lines) and T-421 (`task/T-421-verification` 92ce5c7a) both added `onTap` to the segment `Semantics`; the merge kept one copy. One T-421 a11y expectation was updated by the Lead to follow FU-556 (the "compare" chip is hidden while compare shows); the affected suites pass (395).
- Goldens were regenerated on GitHub from the merged tree with the gate on: modified `chart_detail` (4), `insights_v2_categories` (4), `insights_v2_categories_hidden` (2) — exactly the files T-421 predicted; new `chart_compare_*` (26).
- The reviewer's answer on switching on: safe; FU-553 concerns the remote `ask_llm` flag, not `ChartsPlusGate`.
- Minors and nits: FU-562…FU-569 in `docs/implementation-status.md`.

**Batch verdict: APPROVED** (T-420, T-421). Milestone M11: 15 of 15.
