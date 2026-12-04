# Batch review M10-6 (T-401 + fixes B-1, B-2)

Reviewer: code-reviewer (batch). Diff: `origin/main...origin/batch/2026-12-04-m10-6`, 9 files.
Run: `flutter test --exclude-tags golden,benchmark test/features/plan_ahead test/features/recap test/features/goals test/features/fees test/features/notifications test/app test/privacy` = 523 passed, 0 failed. Benchmarks run directly: 6 passed.

## Verdicts
| Item | Verdict |
|------|---------|
| T-401 (tests + budgets) | APPROVED (2 minors, 1 follow-up on AC1) |
| B-1 recap notice payload `/recap/<period>` | APPROVED |
| B-2 goal history row layout | APPROVED (1 minor) |

No blocker, no major.

## T-401
Flows are real where it matters: `EncryptedDb.open`, real `GoalsRepository`, `homeModelProvider`, `ForecastRepository.load`, `RecapBuilder.run`, `recapPeriodsProvider`, the real ingest use case with the bundled registry and `FeesRepository`. The screens are pumped through the existing harnesses with the already-computed value fed in as an override (Home model, forecast outcome, fee summary). So data layer to value is proven for real; value to screen reuses harness overrides. This is acceptable for a host test and the header says so.

Findings
- minor, `plan_ahead_flows_test.dart` flow b (the `find.textContaining('Synthetic internet', skipOffstage: false)` after the tap): the Home strip label contains `due.name` (`home_plan_cards.dart:69`) and Home stays in the tree under the pushed route, so this passes even if S-26 does not list the bill. Required change: scope to `find.descendant(of: find.byType(ForecastScreen), ...)`. The `findsOneWidget` on `ForecastScreen` is real.
- minor, flow c share check: it inspects `Text` widgets in the share sheet Column (`recap_share_sheet.dart:93`), not the rendered PNG. It would fail if an amount were added as `Text`/`ShareCard` text (the Column is the nearest Column ancestor, so the `RepaintBoundary` subtree is included; the amounts regex covers both digit sets, and `viewerShowedAnAmount` proves the amounts exist on screen). It would not catch an amount painted by `CustomPaint`. Nothing like that exists today; acceptable. Savings share template is the card hit (saved 61 %).
- nit: the flow d hidden-amounts assertion `isNot(contains('١٠'))` is fine but weak on its own; the `****` check carries it.
- No test that cannot fail otherwise found. Route test (`recapNoticeRoute` -> `RecapTarget`) is a real parse.

Q2 (AC1 "green on the device job"): the flows are host tests, and the device-flows job drives `main()` and cannot seed goals, bills or month-end data. A device run needs an integration_test that opens the app with a seeded encrypted DB and a fake clock (a debug seed hook plus a month rollover). That is a separate task, not worth doing in this batch. Accept with a follow-up: re-word AC1 as "host flows green in app-ci; device seed-hook flows tracked as FU-xxx". The Lead must record that in TASKS.md/implementation-status (the task file still says "all flows green on the device job").

Q3 (benchmarks): `@Tags(['benchmark'])` at library level, so excluded by `--exclude-tags golden,benchmark` and picked up by the `perf` job (`flutter test --tags 'benchmark && !db-platform' --concurrency=1`, app-ci.yml:278). Run here: goals list 281-370 ms (budget 1.5 s), set-aside 1-2 ms (200 ms), the others pass. Gate is 6th of 7 after warm-up. Budgets are about 4-8x host, which is sane for shared runners; the pure-compute ones (forecast build 50 ms vs under 1 ms host) are looser than needed but match the existing T-388 budget. The perf job already has a retry. Docs rows match the test names.

Q6: `app/test/privacy` untouched in the diff; the privacy suite passes (allow-list unchanged). No `lib/` change touches networking.

Scope: only test files, the two named product files, one harness `overrides` param, one assertion update in `recap_builder_test.dart`, and the budget doc. No drive-by.

## B-1 (`recap_notice.dart:21,68`)
- Key correctness: `scheduleRecapNotice` runs for the running cycle; the recap built when that cycle ends is stored with `periodStart: ended.key` (`recap_builder.dart:142`). The cycle that is running at schedule time is the one that has ended when the alarm fires at 09:00 on `running.end + 1`, so `running.key` is the recap period. `recapPeriodsProvider` groups on `periodStart`, and `openRecap` matches `p.periodStart == period`. Same key.
- Route: `notificationTargetFor('/recap/<YYYY-MM-DD>')` matches `_id` and gives `RecapTarget(period)` (`notification_routes.dart:81`), and `notification_taps.dart:183` calls `openRecap(period:)`.
- Never-built period (cycle stopped qualifying, or payday schedule changed so the key differs): `openRecap` falls back to the newest unseen recap, else the newest, else the empty list. Sensible. The alarm is also cancelled when the cycle stops qualifying.
- Old alarms with payload `/insights`: still parse to `InsightsTarget` (line 67), so they open Insights as before. Harmless.
- Payload carries a date only; no financial data.

## B-2 (`goal_detail_screen.dart:495-520`)
- RTL: `Column(crossAxisAlignment: start)` and directional padding, `Icons.chevron_right` mirrors by text direction. Safe.
- Amount: `AmountText` is outside the `Expanded` so it keeps its full width; the label takes the rest (2 lines, ellipsis), date below. Row min height 56 (>= 48 dp); semantics label unchanged and still passes through `a11yAmounts`; hide-amounts masking goes through `f.amountOf`/`AmountText` as before (a11y test "hidden amounts leave no mask glyph" passes). No new strings.
- minor: the new B-2 test only asserts `takeException` is null; it does not assert the amount text is fully visible. A very wide amount (7 digits plus currency at 130 %) could still overflow since the amount is not flexible; unlikely for goals but not covered. Not blocking.
- Goldens: goal-detail goldens change with this layout; the Lead regenerates them on GitHub (not run here).

## Answers (short)
1. Real data layer, harness-fed screens; assertions meaningful; two weak spots above (S-26 name scope, PNG check via Text).
2. Accept host flows plus a follow-up for the device job (needs a seed hook and fake clock). Fix the AC wording.
3. Yes, tagged and picked up by the `perf` job; budgets sane.
4. Same key (`Cycle.key` = recap `periodStart`), period is the cycle the recap is about; unknown period falls back; old `/insights` alarms harmless.
5. B-2 OK (see above).
6. Privacy allow-list unchanged; suite green.

## Lead delta check (2026-12-04)

- Review minor on flow b fixed by the Lead (test only): the "due is listed" assertion is now scoped to `ForecastScreen`; the flow b tests pass.
- T-401 AC1 reworded in the task file (host flows; device job → FU-535), as the review asked.
- Goal-detail goldens regenerated on GitHub from the merged tree (B-2 layout).
- Other minors: FU-536, FU-537.

**Batch verdict: APPROVED** (T-401, fix B-1, fix B-2). Milestone M10: 25 of 25.
