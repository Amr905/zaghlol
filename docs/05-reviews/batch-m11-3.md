# Batch review M11-3 (charts plus: Ask from a chart, category page, docs)

Branch `batch/2026-12-06-m11-3` (head 39ac345d), diff `git diff origin/main...origin/batch/2026-12-06-m11-3`. Reviewer: Opus (code + security for the C4 task). Tasks: T-417 C4, T-418 C2, T-419 Docs.

Local runs (goldens and benchmarks excluded): `flutter analyze` clean; `dart format --set-exit-if-changed lib test` 0 changed; app `ask insights transactions budget goals privacy app core`: 3220 passed, 1 skipped; `zaghlol_parsing`: 2339 passed. Golden baselines for the new goldens (`chart_ask_row_*`, `chart_ask_pushed_*`, `insights_category_page_*`) are **not committed yet**; they must be in the branch before the GitHub run.

| Task | Verdict | Blocker | Major | Minor | Nit |
|------|---------|---------|-------|-------|-----|
| T-417 | CHANGES_REQUESTED | 0 | 2 | 5 | 2 |
| T-418 | APPROVED | 0 | 0 | 4 | 2 |
| T-419 | APPROVED | 0 | 0 | 0 | 0 |

Privacy / security: the core guarantee (no chart chip can reach the online helper) **holds**. No High or Medium. Two Low items (T-417 M-1, M-2), both about the consent / masking UX, not about data leaving the phone.

---

## T-417 Ask from a chart — CHANGES_REQUESTED

### AC → test map
| AC | Evidence | Result |
|----|----------|--------|
| FU-530 goal name masked; fails without goal names; allow-list unchanged | `test/features/ask/application/chart_chip_flow_privacy_test.dart` group "FU-530" (incl. control without goals); `test/privacy` ran green, no allow-list change in the diff | PASS (but see M-2) |
| Negative proof 1 | `ask_chart_chips_privacy_test.dart` "NEGATIVE PROOF 1" (3 engine modes × every chip × 9 period kinds, > 100 sends) | PASS, re-run red (below) |
| Negative proof 2 | `chart_ask_row_test.dart` "NEGATIVE PROOF 2" (12 chips, HttpOverrides spy) + control | PASS, re-run red; weaker than the design note says (m-2) |
| Negative proof 3 | `chart_chip_flow_privacy_test.dart` "NEGATIVE PROOF 3" (10 phrasings ar/en/MSA/Arabic-Indic digits) | PASS, re-run red |
| Typed question on pushed S-50 reaches the flow after consent | `ask_two_screens_test.dart` | PASS (same navigator only; see M-1) |
| Chips per A-84; hide rules; no empty row; loading/error/thin/unsupported/locked | `ask_chart_chips_privacy_test.dart` "chip table and availability"; `chart_ask_row_test.dart` group "row" | PASS. Table equals A-84 and tech spec §4.1 exactly |
| Pace label vs answer | `chart_ask_row_test.dart` "pace label…" ×2; both read `AskEngine.paceFor` | PASS |
| Pushed over S-21, bubble = chip text, back, one session, tab works after | `chart_ask_row_test.dart` "tap opens Ask…"; `ask_two_screens_test.dart` | PASS (scroll kept is implied by `push`, not asserted) |
| Gate off: no row | `chart_ask_row_test.dart` "gate off" | PASS |
| Goldens chip row ar/en × light/dark × 100/130 %, pushed header | `chart_ask_row_golden_test.dart` | Tests exist; **baselines missing** |
| Redaction | `ask_chart_chips_privacy_test.dart` "redaction"; `AskRequest.toString` redacted | PASS |

### Negative proofs re-run by the reviewer (break, confirm red, restore)
1. `sendBound` changed to `_run(label, AskTextRequest(label))` (`ask_chat_controller.dart:138`): proof 1 red (5 tests, flow built / called, retry type), proof 2 red (`spy.requests == ['POST','POST','POST']`). Restored.
2. `_AskFromChart` changed to call `sendText(widget.label)` (`ask_route.dart:44`): proof 2 red (3 POSTs). Proof 1 does not see this (controller-level), as expected. Restored.
3. Parser: the three new intents removed from the scores (`ask_parser.dart` before the suppress step): proof 3 red (6 of 10 phrasings fall back). Removing only `intentSuppresses` keeps proof 3 green, correctly, since the phrases still resolve to some local intent. Restored; `git status` clean.

### Core guarantee (Lead question 1)
`grep` of `app/lib`: `llmAskFlowProvider` is read only in `_answerOnline` (`ask_chat_controller.dart:285`); `askQuotaSnapshotProvider` is invalidated only there (`:304`) and watched by the S-50 counter line (`ask_screen.dart:743`, a local store read); the consent host is used only by `SheetConsentPrompter`, which only the flow calls. `_answerOnline` takes `AskTextRequest` (compile-time), and the `switch` in `_answer` (`:224-230`) is the only caller. Paths checked:
- Retry of a failed bound answer: `retry` → `_answer(AskBoundRequest)` → local (tested).
- Follow-up chips under a bound answer: every caller of the controller (`sendChip`, `runLocalPlan`, `retry`, `sendText`) was listed; follow-ups call `sendChip` / `runLocalPlan` (local). Only the text field calls `sendText`.
- Clarify chips: only produced by the online flow, so only after a typed question.
- Pushed screen's text field: `sendText` → online after consent, by design (tested).
- Chat state is in memory only; nothing restores a request.
- An exception in `_answerLocal`: caught, stays local (`AskUnavailableAnswer` with a local retry). An `Error` escapes (m-1): stuck UI, no leak.
- First-frame `sendBound` vs typed message: both check `thinking`; the second is dropped. No path from a dropped bound request to the flow.
- HTTP: the app's only client is `dart:io HttpClient` in `core/backend/transport.dart:113`, which `HttpOverrides` catches on the main isolate.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** (privacy: Low) | `app/lib/features/ask/presentation/llm_ask_ui.dart:77-87` | The consent target is "latest attached screen whose route `isCurrent`". In the app, S-21 and the pushed S-50 live on the **Insights branch navigator** and the tab's S-50 on the **Zaghlol branch navigator** (`app_router.dart` `StatefulShellRoute.indexedStack`). Both routes are `isCurrent` in their own navigators, and go_router keeps the inactive branch mounted behind `Offstage` + `TickerMode(enabled: false)` (`go_router-18.1.4/lib/src/route.dart:1777-1779`). So: open Ask from a chart, leave it open, switch to the Zaghlol tab (the bottom bar stays) and type a first question → `showModalBottomSheet` (nearest navigator, `consent_sheet.dart:78`) opens on the **hidden** Insights branch. The tab sits in "sending" until the user goes back to Charts and finds a consent sheet there. The reverse order (tab mounted after the pushed screen, type on the pushed one) fails the same way. `ask_two_screens_test.dart` pushes on the same navigator as the tab, so it cannot see this. Nothing is sent without consent (the sheet still shows the masked preview), hence Low. | Pick only a visible screen: skip entries where `!TickerMode.valuesOf(s.context).enabled` (or an `Offstage` ancestor), then `isCurrent`; if none is visible return null, so the prompter declines (`AskLlmConsentDeclined`) instead of opening an invisible sheet. Add a widget test with two branch navigators in an offstage/`TickerMode` shell (or the real router): pushed screen open on branch A, type on branch B → sheet on B; and the reverse. About 10 lines + test. |
| M-2 | **major** (privacy: Low) | `app/lib/features/ask/data/mask_sources_drift.dart:180-191` | Each goal becomes its own `MaskMerchant('goal:<id>', [name])`. When two goals share a name (archived ones are included, so "Travel" 2025 + "Travel" 2026 is likely) or a goal has a merchant's name (goal "IKEA", merchant IKEA), both entities hit the same span, and `ReferenceMasker` returns `MaskUnresolved(ambiguousName, candidates: 0)` (`reference_masker.dart:638-646`). Probe run by the reviewer: `"how much did I spend on travel insurance"` with two "Travel" goals → ambiguousName, 0 candidates; `"what did I spend at ikea"` with merchant + goal IKEA → same. The flow then shows a clarify bubble (`chatClarifyNoAccount`) with no chips, for **every** question containing that word. Before FU-530 the merchant question worked. Nothing is sent (safe), but the helper is dead for those words. | Merge goals with the same folded name into one entry (e.g. `goal:<first id>` with the name), and skip a goal name that already masks as a merchant (it is masked anyway). Tests: two goals with one name and a goal named like a merchant → `MaskResult`, name masked once. About 15 lines + test. |
| m-1 | minor | `app/lib/features/ask/presentation/ask_chat_controller.dart:254` | `_answerLocal` catches `Exception` only. An `Error` thrown by `askResolved` (a `StateError` / `TypeError` in a new intent) escapes, and `thinking` stays true: the chart chips stay disabled and the field stays busy until restart. No privacy impact (it never falls through to the online path). The same pattern existed for typed and chip requests. | `on Object` (or a `finally` that clears `thinking`), with a test using an engine that throws an `Error`. Follow-up is fine. |
| m-2 | minor | `app/test/features/insights/presentation/charts/chart_ask_row_test.dart:168-219, 257-268` | Proof 2 is weaker than the design note says ("the injected backend/gateway client providers are the real ones pointing at it"). `llmAskFlowProvider` is overridden by a hand-built `LlmAskFlow` whose client `_HttpLeg` creates a `dart:io HttpClient` itself, and the quota providers are overridden. It would not catch a request made through the real `GatewayLlmAskClient` → `LlmGatewayClient` → `Transport` wiring if that ever stopped using `dart:io`, nor a request from another isolate (`HttpOverrides.global` is per isolate). It does catch any `dart:io` request on the main isolate. Proof 1 plus the type-level switch is the real guarantee; proof 2 is a useful backstop. | Follow-up: build the flow from the real `llmAskFlowProvider` with `llmGatewayClientProvider` on a real `Transport` (its `HttpClient` from the spy), and correct the design note. |
| m-3 | minor | `app/lib/features/insights/presentation/charts/chart_ask_row.dart:138-152` | The chip is disabled only once `thinking` is true, which happens in the pushed route's post-frame callback. A quick double tap pushes **two** Ask screens; the second `sendBound` is dropped (or asks twice if the first answer already finished). Also, if a typed online question is still out when the pushed screen opens, `sendBound` is dropped silently and the screen shows no chip bubble. | A per-row "opening" guard (ignore taps until the push future completes), and a test for a double tap. |
| m-4 | minor | `app/lib/features/ask/data/mask_sources_drift.dart:186-191` + `app/lib/features/ask/application/plan_executor.dart:250-255` | Common-word goal names («سفر», "car") now mask ordinary questions: `"…on car insurance"` → `"…on ⟦MERCHANT_1⟧ insurance"`; «على السفر» → «على ال⟦MERCHANT_1⟧». The helper then plans a merchant filter, the executor runs `merchantSpend` on `goal:<id>`, finds nothing and answers "no data" (spend/compare stop at `noData`; no wrong figure). So "finds no data, safe" is right, but those questions lose their answer. Word boundaries hold ("carrots" is not masked). This is the trade-off the PO chose for FU-530. | Follow-up (FU): a dedicated `⟦GOAL_n⟧` placeholder kind (allow-list change, PO/architect decision), or have `_fromMask` treat a `goal:` merchant target as a goal (goal ops) or as "not found" with its own message. |
| m-5 | minor | `app/test/features/insights/presentation/charts/chart_ask_row_test.dart:586-621` | "Back → S-21 at the same scroll" is not asserted (only that S-21 is there). `push` keeps the page state, so it holds, but the AC asks for it. | Add a scroll-offset check to the tap test. Follow-up is fine. |
| n-1 | nit | `app/test/features/ask/presentation/ask_chart_chips_privacy_test.dart:79-82` | `_FailingFlow.ask` calls `fail()`, which throws `TestFailure` (an `Exception`). `_answerOnline`'s `on Exception` would swallow it into an "unavailable" bubble. The proof stays red only because of the `flow.calls` / `flowBuilds` counters (confirmed in re-run 1). | Comment that the counters are the guard, or record the call and return an empty stream. |
| n-2 | nit | `app/lib/features/ask/presentation/llm_ask_ui.dart:82` | `ModalRoute.of(s.context)` from a getter outside build adds an inherited dependency to that element each time the prompter asks. Harmless, but `ModalRoute.of` with `listen: false` semantics isn't available, so keep the call inside the M-1 fix and comment why. | With M-1. |

Other checks: `AskScreen` attaches in `initState` and detaches in `dispose` (no leak; `attach` removes a previous entry for the same owner). One session: `askChatProvider` is app-wide; a chip while the tab is mid-answer is disabled (`thinking`), so the state can't interleave. FU-529 m-1: `maxWidth` 0.7 × screen width and ellipsis on the goal chip only. `askPaceProvider` is `autoDispose`, unknown code → null (FU-551). Chips ≥ 48 dp, wrap, hint semantics, selection haptic, `ZType.label`, RTL `chevron_left` mirrors. No `double` money; no logging added.

### Security part (C4)
- Online helper boundary: holds structurally (sealed type + typed parameter) and by three red-confirmed proofs. **No finding above Low.**
- FU-530 masking: every outgoing field is `masked.sentText` only (`llm_ask_client.dart:1-5`; the gateway gets no history and no facts), so masking the question text covers every field. The leak check (`_leaks`) includes the merchant list, so it now also covers goal names. Goal names shorter than 2 folded characters are not masked (same rule as merchants): Info. Privacy contract test green; no allow-list change.
- Unmasking: a placeholder for a goal maps to `MaskTarget(merchant, merchantId: 'goal:<id>')`; it never shows another merchant's data (m-4).
- Logs: `AskRequest`, `ChartAskBinding` print `<redacted>`; no new `diag_log` call.

---

## T-418 Category page S-29 and entry points — APPROVED

### AC → test map
| AC | Evidence | Result |
|----|----------|--------|
| Dining "November" tiles + subtitle | `category_page_screen_test.dart` "tiles and subtitle, ar/en" | PASS, except the percent sign (m-3) |
| Over budget / no budget link / non-cycle count tile / count 0 | same file, `:197-243` | PASS |
| Place rows; no-place and Other not tappable; cash note | `:274`, `:300` | PASS |
| All-transactions button (24) | `:312` | PASS |
| Back with scroll from S-21 rows, Overview, Categories tab | `entry_points_test.dart` | PASS |
| Hide amounts | `:379` (amounts, bar labels via `v2AxisMoney`, tip via `chartMoney`, semantics via `a11yAmounts`) | PASS |
| 130 % at 360 dp | `:415` | PASS |
| Goldens incl. hidden; gate-off goldens unchanged | `category_page_golden_test.dart` | Tests exist; **baselines missing** |
| Gate off unchanged | `entry_points_test.dart` "gate off" ×4 | PASS |

Gate off, by reading: `DonutBody` takes the old path unless `large && plus` (slice) or `plus && onOpenEntry != null` (bubble); `DonutRows` wraps rows in the same `Semantics(container: true)` as before; `CategoriesTab` keeps `selected`, `onTap`, the tip strip and `_TrendCard` (`if (!plus) ...[...]` holds the old widgets unchanged); `CategoryBarRow.hint` is null. Same widget tree as `main`. Gate on: "Other" never opens (slice tap and bubble check `isOther`; row lists have no "Other" entry); currency is on every amount (`chartMoney`; the axis uses `chartCompactMoney`); essentials never get a saving or a cut tip (`category_page_rules.dart:96, 133`); the page keys on the selection captured at open (`openCategoryPageFromCharts` → `CategoryPageKey(code, id, selection)`), not on the live Charts period. FU-548 complete: file and test moved, no import of the old path left.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-1 | minor | `app/lib/features/insights/presentation/category_page/category_page_screen.dart:333-349` | EC-95 (budget only in another currency): the tile says «من غير ميزانية» and offers «حط ميزانية». No figure is wrong (no "left" amount is shown in the wrong currency), but the label is untrue for that category. | Follow-up: a "budget in {currency}" label (or the count tile) when a budget exists in another currency. |
| m-2 | minor | `category_page_screen.dart:341-347` | The "set budget" link opens `EditBudgetsScreen` in the page's currency but not scrolled to the category (AC: "S-23 at this category"). | Follow-up: pass the category to `EditBudgetsScreen` and scroll / focus its row. |
| m-3 | minor | `app/lib/features/insights/presentation/charts/chart_format.dart:39` (pre-existing) | `chartPercent` renders `'$p%'`, so Arabic shows «٣١%» with an ASCII percent, not «٣١٪» as the AC and copy deck say. App-wide and on `main` before this batch; not a T-418 defect. | Follow-up (app-wide): render the Arabic percent sign in Arabic-digit mode, with golden updates. |
| m-4 | minor | `app/lib/features/insights/presentation/charts/chart_bodies.dart:513-528` | The S-21 large-donut slice tap (gate on → page; "Other" → nothing) has no test (builder-reported). | Add a widget test tapping a slice and "Other" (fl_chart touch via `tester.tapAt` on a known section). Follow-up. |
| n-1 | nit | `category_page_screen.dart:627-643` | The cash-category note reuses `insightsCoveredEarlier` ("Paid from cash withdrawn earlier: {amount}") with the category total. That reads correctly for `sys:cash` and matches UX §2.5 ("the donut's existing cash note"). | None. |
| n-2 | nit | `category_page_screen.dart:846-849` | A failed tip shows nothing (no error card). Matches the design (the tip is a bonus). | None. |

---

## T-419 Docs: pointers, open questions, copy deck Part 6 — APPROVED

Spot-check: a script compared every Part 6 row (`docs/02-design/copy-deck.md`) with `app_ar.arb` / `app_en.arb`: **55 rows, 0 differences, 0 missing keys**. Pointer rows checked against `docs/01-requirements/charts-plus.md` and `charts-plus-ux.md`: D-110…D-114, FR-CHT-09…24, FR-CHAT-07…11, OOS-25…30, A-79…A-88, OQ-22…27 (§10), UX-D-15…28, C-42…C-45 all exist. No findings.

---

## Cross-task (Lead question 6)
- No clash: T-417 alone edits `chart_detail.dart` (one line, row after `_ChartSection`); T-418 edits `chart_bodies.dart` / `v2/*`. On S-21 Categories with the gate on, the donut rows open S-29 and the chip row sits below the chart; both push on the Insights branch navigator.
- For the compare / verification builders (T-420 and the gate flip): insert the compare block **above** `ChartAskRow` at `chart_detail.dart:144`. The "compare" chip binds `r.previous` (`chart_ask_chips.dart`), not the compare control's chosen basis (average / last year); decide whether the chip follows the control. `ZaghlolNote` is ready for the compare line. Before turning the gate on, M-1 must be fixed and checked on a device with both tabs open (chip from Charts, then type on the Zaghlol tab with no consent stored). Category page goldens and the gate-on `chart_detail_*` / `insights_v2_categories*` goldens need baselines from GitHub.

---

## Fix-round brief (by lane)
**Lane A (app core / Ask), one fix agent, Sonnet, effort low:**
1. M-1 `llm_ask_ui.dart` `_target`: skip screens whose `TickerMode` is off (offstage branch); null when none visible. Widget test with two branch navigators (or the real router): sheet opens on the visible branch, both orders. About 10 lines + 1 test (~80 lines).
2. M-2 `mask_sources_drift.dart`: one entry per folded goal name; skip goal names already present as merchant names. Tests: two goals with one name; a goal named like a merchant → `MaskResult`, masked once. About 15 lines + 2 tests.
3. Optional in the same pass (trivial): m-1 `on Object` in `_answerLocal` (1 line + test).

Size: about 25-30 production lines plus tests, so a Lead delta check is enough if each fix has a test that fails without it.

**Lane U:** no fix needed. Follow-ups: T-418 m-1…m-4; T-417 m-2…m-5, n-1.

## Delta re-review (fix round)

Delta `fb7a2803..58ff08a7` (app/lib ~95 lines + tests). `flutter test --exclude-tags golden,benchmark test/features/ask test/features/insights/presentation/charts test/privacy test/app`: 622 passed, 0 failed (includes the privacy negative proofs).

- **M-1: CLOSED.** `AskConsentHost._target` now requires mounted, `TickerMode` enabled and a current route; otherwise null and `SheetConsentPrompter.prompt` returns false (declined, same path as before for "no S-50 on screen"). The real shell is `StatefulShellRoute.indexedStack` (`app_router.dart:98`), which keeps inactive branches offstage with tickers off, so the signal matches. Other ticker-disablers (`app_lock_gate.dart:174` when locked, `db_open_gate.dart:38` on failure) hide the screen anyway, so declining there is correct; a dialog over the Ask route makes it non-current and declines, which is acceptable. The new `ask_consent_host_tabs_test.dart` mirrors the shell (Offstage + TickerMode + one Navigator per tab) and covers tab A visible, tab B visible, and none visible (null); it fails against the old fallback.
- **M-2: CLOSED.** One entry per folded goal name (raw spellings merged, lowest id wins); a goal whose folded name matches a merchant/recurring/transaction name is skipped, since the other entry already masks that word, with the same `foldKey` on both sides so case/spelling variants are covered. The allow-list is unchanged. The test covers same-name goals (case differs), a goal named like a recurring item, and asserts neither word is in the sent text.
- **m-1: CLOSED.** `catch (_)` in `_answerLocal` maps to `AskUnavailableAnswer`, so thinking is always cleared. Nothing is logged or rethrown, and there is still no path to `_answerOnline`. `ask_screen_test` covers a thrown `StateError` (an `Error`, not an `Exception`) in both locales.
- **m-3: CLOSED.** An `Expando<bool>` on the `NavigatorState` ignores a second tap while the first push is open. `whenComplete` clears it on any pop (button or back gesture). The double-tap test shows one pushed screen (attachedCount 2).

New findings:
- nit, `ask_route.dart:22-25`: if `nav.push` throws synchronously, the flag stays true and chips on that navigator stay dead. Practically unreachable. Optional: set it inside a try/catch.

**T-417 verdict: APPROVED.** No blocker or major.

## Lead note (2026-12-06)

- Fix round (`fix/m11-3-ask` ddc5caac, ~95 lib lines) closed M-1, M-2, m-1 and m-3; covered by the delta re-review above (too large for a Lead delta check). The builder showed all seven new tests red with the lib change stashed.
- Gate-on goldens (category page, chip row, pushed Ask header) were generated on GitHub from the merged tree; no existing golden changed.
- Minors and nits: FU-553…FU-561 in `docs/implementation-status.md`. FU-553 is a device check for the PO before the gate is turned on.

**Batch verdict: APPROVED** (T-417, T-418, T-419).
