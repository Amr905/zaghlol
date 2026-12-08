# Batch review — batch/2026-12-08-m12-3

Reviewer: code-reviewer (Opus). Scope: `git diff origin/main...batch/2026-12-08-m12-3`. Ran only `t435_labels_test.dart` and `recap_viewer_test.dart` (38 pass).

## T-433 (C2, test-only: explorer `plan` slice) — APPROVED

Scope: only `integration_test/` and `.github/` changed; no app code.

- Data is synthetic: invented merchants, accounts and last4s, and no SMS bodies. All amounts are integer minor units (`Money(egp, int)`, raw `*_minor` columns). USD rows are kept apart and never summed with EGP.
- Seeding writes to the app's own encrypted DB through `appDatabaseProvider`. Nothing is sent to the backend and no sensitive logging; the `_stage` prints carry only stage names and timestamps.
- Plumbing is consistent: `plan` is in the workflow choice list, the `all` matrix and the `device-flows.sh` runs. `special` and the screen-count expectation are updated.
- Findings:
  - minor, explorer_plan_seed.dart (savings loop): `for (final (i, off) in [...]) { ...; if (i == 4) break; }`. The break is dead code, since 4 is the last element. Remove it.
  - nit, explorer_plan_seed.dart (`seedPlanStory` result): returns zero-filled `goalIds`/`streakRows`, which is confusing. Its only consumer is a discarded value in the test. Fine.
  - nit, app_explorer_test.dart, recap-viewer visit: the comment says "right and left thirds" but it only taps at 0.15 width. This is correct only if the app treats that side as "next" in RTL; it is untested on LTR variants. Not blocking.
- AC→test: n/a (the explorer is the test). It runs only on the emulator and is checked by the batch GitHub run (`plan` job).

## T-435 (C2: recap header, forecast min label, saved-months average label) — APPROVED (with follow-ups)

Production diff:
1. recap_viewer.dart: the header is now two runs (`Row` with `Flexible` title plus position) with no «·». It is correct in RTL and LTR, and the `Flexible` handles 1.3× text. I checked the other recap/compare joins: the only remaining «·» is the currency-code join in recap_list_screen.dart:121. That is Latin codes, not digits, so it is safe.
2. forecast_bars.dart: `forecastLabelLiftLines` adds blank trailing lines to the tooltip so the label clears taller neighbouring bars. The math is sound. The lift is bounded by the 25 % headroom (40 px), which is more than a label line. Money is still integer until the fl_chart boundary. `TextPainter` uses `textScaler`, so 1.3× is handled. The label is created per tooltip, so it runs only on build.
3. saved_months_chart.dart: `averageLabelOffset` picks the first of four candidate spots that overlaps no value label, and falls back to the original spot. The value-label rects are recomputed in the painter, so they must match the real paint code; the duplication is a drift risk.

Findings:
- minor, t435_labels_test.dart (whole file) and AC→test: tests cover the pure helpers only (`averageLabelOffset`, `forecastLabelLiftLines`). No rendered widget test proves the painter or tooltip actually uses them, so the wiring (the `taken` rect computation, the `'\n' * lift` call) is unverified. The recap test is the only widget-level one. Required: one pumped `SavedMonthsChart` or `ForecastBars` widget test, or a goldens/explorer check from the `plan` slice. A follow-up is acceptable. Rating: partial coverage, acceptable for C2 since the logic lives in the helpers and the explorer `plan` slice screenshots both screens.
- minor, recap_viewer_test.dart:88-102: the new test checks `findsNothing` for «·» in the recap viewer, `ar` and `en`, but does not check the title and position are both present, or 1.3× on the header (the existing 1.3× test covers overflow generally). Add `expect(find.text(position))`. The test does fail without the fix.
- minor, AC gap: the AC asks for True Black variants, 1.3× text, hide-amounts masking and a golden list. The builder has no dark or 1.3× variants for the two charts. No colours changed, so dark risk is low. Hide-amounts: the forecast tooltip calls the existing `money()`, so masking is unchanged (not re-verified by a new test). Rating: acceptable gap, track as a follow-up (add a 1.3× forecast-bars widget test, since the lifted label is the most layout-sensitive change).
- nit, saved_months_chart.dart: the value-label rect construction duplicates the later paint loop. Extract a shared helper to prevent drift.
- nit, forecast_bars.dart: the file's whole `build` body is re-indented inside `LayoutBuilder`, which makes the diff large. No functional issue.

No blockers or majors.

## Summary
- T-433: APPROVED. T-435: APPROVED (minors to follow-up: rendered-widget, 1.3× and dark coverage for the two chart fixes).
- Blockers: none. Majors: none.
