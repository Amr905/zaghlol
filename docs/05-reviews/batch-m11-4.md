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

