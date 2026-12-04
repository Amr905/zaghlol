# Review — batch M10-5 (T-395, T-396, T-397, T-398 + Lead glue)

| Field | Value |
|-------|-------|
| Reviewer | code-reviewer (one round; code and privacy in one pass) |
| Date | 2026-12-04 |
| Diff | `git diff origin/main...origin/batch/2026-12-04-m10-5` (head `c4490144`), generated l10n and golden PNGs skipped |
| Checks run | `dart test --exclude-tags golden,benchmark` in `packages/zaghlol_parsing`: 2332 passed. App (`test/app test/features/{recap,ask,notifications,settings,home,onboarding,goals,forecast,fees,streak,insights,transactions} test/core`, same excludes): 3516 passed, 1 skipped. `flutter gen-l10n`: generated files are up to date, ar/en ARB keys match. `flutter analyze` on the touched feature folders: no issues. Goldens not judged (GitHub). |

| Task | Verdict |
|------|---------|
| T-395 recap viewer, share, list, banner, FU-517 | **CHANGES_REQUESTED** (1 major) |
| T-396 setup goal question, finish-setup card, goals follow-ups | **APPROVED** (minors only) |
| T-397 notification types, tight-day, deep links, streak switch | **APPROVED** (minors only) |
| T-398 Ask local intents | **CHANGES_REQUESTED** (1 major) |
| Lead glue `openRecapFromNotification` | OK (see T-395 M-1: it depends on the fix) |

---

## T-395 — Recap story, share sheet, list, Home banner, FU-517 — CHANGES_REQUESTED

### Acceptance criteria
T-395's AC list was checked against `recap_viewer_test`, `recap_share_test`, `recap_entry_points_test`, `recap_alarm_test` and `recap_golden_test`. All map to tests: tap zones in both directions, no auto-advance, hide-amounts masking, hard month neutral copy and pose, the share image holds no amount (savings template with `showAmounts: false`, others with `forShare`), seen marking, the banner's three-day window, list ordering, alarm cancel/re-check. Goldens not judged here.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** | `recap/application/recap_view_providers.dart` (`recapPeriodsProvider`), `recap/data/recap_providers.dart:94-103` | `recapPeriodsProvider` is a plain, cached `FutureProvider`. Nothing invalidates it when `RecapBuilder.run()` stores the new cycle's recap (only `markSeen` and the retry buttons do). On the first launch of a new cycle Home builds first and reads an empty list; the resume job then creates the recap and the cache stays empty. Result: the Home banner does not show, the Trends row does not show, and a tap on the "recap ready" notification (Lead glue -> `openRecap` -> `container.read(recapPeriodsProvider.future)`) opens the empty list instead of the recap. It is fixed only by a process restart. The tests override the provider, so none catch this. | After `builder.run()` in `recapResumeProvider`, call `ref.invalidate(recapPeriodsProvider)`. Add a test: a provider read, then `run()` creates a row, then the list is not empty. About 5 lines + 1 test. |
| m-1 | minor | `recap/data/recap_providers.dart:134`, `recap_builder.dart:226` | `recapNoticeWiringProvider` runs `recapNoticeSyncProvider` on every `TransactionsChanged`. Each run loads the running cycle's rows (`runningCycle()` plus `runningQualifies()` -> `loadRows`), reads settings and makes a platform schedule/cancel call. The `running`/`again` guard is correct and caps a burst at one run in flight plus one queued, so it cannot stack up. But during a first SMS scan (a stream of events) it becomes a back-to-back loop of full running-cycle loads on the DB. Same pattern as `streakWiringProvider`, so consistent, but the cost is higher here. | Add a short debounce (about 2 s trailing) or skip while a scan is in progress. Follow-up, not a blocker. |
| m-2 | minor | `recap/presentation/recap_card_text.dart:122`, `recap_viewer.dart:415` | When a top-merchant name cannot be resolved (catalog row removed, key not `c:`/`n:`), `headline` is `''`. The viewer shows the label "Most visited · N visits" with no name, and the share image the same. Misleading but not harmful. Rate: minor. | Drop the card (the selector should skip `topMerchant` when the name is empty) or fall back to a neutral label. Follow-up. |
| m-3 | minor | `recap/presentation/recap_viewer.dart:150-160` | `_markSeen` runs in `initState`. A deep-link push while the app is locked builds the route offstage (`AppLockGate` wraps the navigator in an `Offstage`), so the recap is marked seen and its banner/alarm dropped before the user has seen it. Nothing is visible while locked, so this is not a privacy issue. | Mark seen only when the route is current and the app unlocked (or accept and note). Follow-up. |
| n-1 | nit | `recap/presentation/recap_share_sheet.dart` | No "show amounts" switch on the share sheet. Stricter than FR-RCP-03 / FR-SHR-02 ("hidden by default", user may turn on). **Acceptable**: the safer direction, the sheet says "Percentages only, no amounts", and the spec's own toggle can come later. Note that the top-merchant and category names do appear in the image (no amount, no account name or number, so within the stated rule). | None. Record as a conscious deviation in the status doc. |
| n-2 | nit | `recap_card_text.dart:80` | `spentBps` returns `.toInt()` of a BigInt: fine, no double. No action. | — |

### Answers (Q2)
- Shared image: only percentages, words, month, merchant/category names. No amounts, account names or numbers (`forShare` drops the goals headline; savings template `showAmounts: false`). The only output path is `shareSheetProvider.sharePng` (OS sheet). Nothing is uploaded.
- Hide-amounts: the viewer masks via `chartMoney`. Percentages stay.
- No auto-advance, no timers. Tap zones are a `Row` in the ambient direction, so "previous" is the start side in both RTL and LTR; each zone is 40 %.
- Hard month: neutral copy set and `tourGuide` pose; never `proud`.
- FU-517: payday change cancels the old-key alarm, a non-qualifying running cycle cancels, an unchanged key reschedules under the same id.

---

## T-396 — Goal question, finish-setup card, goals follow-ups — APPROVED

### Acceptance criteria
Engine order budget -> backup -> goal, one suggestion at a time and "handled for good" are covered in `contextual_test`. Per-platform steps and "payday and backup are not steps" are in `home_cards_test`. UI is in `home_cards_view_test`; follow-ups in `goals_ui_test`. Goldens in `home_cards_golden_test` (not judged). Result: all PASS.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-1 | minor | `home/presentation/cards/home_cards_view.dart:81` + `home_cards.dart` | **Missing "Setup complete" message** (UX §7: "card replaced once by C-19 'Setup complete' and never shown again"). The card just disappears when the last step is done. Not in the task's AC. | Follow-up (FU), about 40 lines + l10n. |
| m-2 | minor | `home_cards_view.dart:66-100` | **Two-prompt cap (UX-D-09)** is not implemented, but plan-ahead-ux.md's deviation table says it is replaced by the app's own rule. A user can see suggestion + finish-setup + review tip + recap banner together on Home. The app-lock offer is hidden while the card shows, so the max is two prompts plus the tip and banner. Acceptable; rate minor. | None, or an FU for a hard cap if the PO wants it. |
| m-3 | minor | `goals/presentation/goal_detail_screen.dart:142` | A downgraded Free user can still open the edit sheet of a gold goal and, with the new `setGoldAmounts`, change its amounts. Entries are gated (`_blockedByGold`), the edit form is not. Not in the task. | Gate the edit action like `_open` (`_blockedByGold`). About 3 lines. Follow-up. |
| n-1 | nit | `home_cards.dart:77-86` | `setupContextProvider` now reads the goals list and `txns.count()` on every invalidation, only when goals are on. Cheap. | — |

### Answers (Q3)
- **Asked once, never nags**: the goal question reuses `setup_suggestions_handled` (slug `goal`). Any chip tap, the dismiss, or an existing goal (any status) ends it. It needs at least 5 transactions and the goals gate. Correct; the SuggestionCard `case goal` returns an empty widget, only reachable through the dedicated card.
- **`setGoldAmounts`**: correct. Repo -> DAO transaction; checks `unit == gold` (a money goal throws `unitMismatch`); both values are int milligrams; no double. Gold gating of the *create* path was already there. See m-3 for the edit path.
- **`savedState`**: correct (linked money goal saves the account balance floored at 0; hidden linked account -> 0 and `counted: false`; the "Not counted" support line comes first in `goalSupportLine`). NOTE: Ask (T-398 M-1) does not use it.
- **App-lock offer vs finish-setup card**: the offer is hidden only while the card shows (`open.isEmpty` condition). The lock step in the card is itself a way to turn the lock on. If the user dismisses the card (x), `open` becomes empty and the offer returns (unless already handled). So there is no way a user never sees a route to the lock; settings has it too.
- **Lock step**: it calls `homeCardActionsProvider.enableAppLock(reason)`, the same function the existing `AppLockOfferCard` uses. It goes through `appLockControllerProvider.notifier.enable(reason)` (the OS authentication prompt), with the hide-amounts-first ordering and rollback of FU-172b. Not a bare setting write. Failure shows the existing snackbars.

---

## T-397 — Notification types, tight-day alert, deep links, streak switch — APPROVED

### Acceptance criteria
Covered by `tight_day_notice_test` (schedule, replace, past-time, cancel others, empty forecast, toggle off), `notification_routes_test`, `notification_deep_links_test`, `notifications_settings_screen_test`, `pigeon_notification_gateway_test`, `settings_screens_test`, `NotificationChannelsTest.kt`. PASS.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| m-1 | minor | `notifications/presentation/notifications_settings_screen.dart:318` (and `notification_types.dart` `goals`) | **Goal alerts have no producer.** The "Goals" toggle is shown when `GoalsGate.enabled`, but nothing schedules a `NotificationType.goals` alert. A switch that does nothing misleads. | Hide the row until a producer exists (a one-line `false &&` guard or a const), or file the producer as a follow-up with an owner task. Not a blocker. |
| m-2 | minor | `forecast/data/forecast_providers.dart:117-138` | Timeout/failure is swallowed with `on Object {}` and **no diag code**, unlike `recapResumeProvider` (which records `resumeFailed`). A `TimeoutException` from the 20 s guard is invisible. State is safe: scheduling happens only after the read succeeds, so there is no half-scheduled state; the abandoned refresh just completes in the provider. | Record `DiagCodes.resumeFailed` (code only, never the error text) like the recap job. About 6 lines. |
| m-3 | minor | `forecast_providers.dart:122` | Uses `ForecastGate.enabled` directly while the rest uses the overridable `forecastEnabledProvider` added in the same file; tests can't switch it. Also `ref.refresh(forecastProvider)` recomputes the forecast on every cold start and every resume (both resume jobs). | Use `ref.read(forecastEnabledProvider)`. Optional: skip the refresh if the cached value is recent. |
| m-4 | minor | `tight_day_notice.dart:42` | The cancel loop makes up to `maxForecastDays` platform cancel calls per run. | Optional: only cancel days recorded in a settings key. Follow-up. |
| m-5 | minor | `notifications_settings_screen.dart:113-127` | Turning the tight-day (or recap) switch off cancels the alarm only at the next resume (`scheduleAt` cancels when the type is disabled). Between the toggle and the next foreground the 19:00 alert can still fire. Same behaviour as the other types today; the text carries no amount. | Call `tightDayResumeProvider` from `_set` when the switch goes off. Follow-up. |

### Answers (Q4)
- **Idempotent**: id is stable per (subject `tight`, tight day); scheduling again replaces; an alarm whose time passed is not rescheduled (`scheduleAt` returns false when `!when.isAfter(now)`), so one warning per low day. It is cancelled when the forecast is not tight (`belowThreshold` false), empty, the tight day moved (loop cancels every other day) or the type is off (`scheduleAt` cancels). Toggle-off timing: see m-5.
- **Text has no amounts**: title and body are the same for redacted and normal text, both from l10n without figures.
- **20 s timeout**: safe (see m-2). No half-scheduled state; the error is swallowed without a diag code.
- **`streakShowProvider`**: the fix is correct. Before, `settingProvider(Settings.streakShow)` built a new provider on each call, so the Home card and Preferences never shared state. Now one top-level provider backs the Preferences switch and `homeStreakProvider`.
- **Kotlin channel list**: `zaghlol_alert_goals`, `zaghlol_alert_tight_day` match `pigeon_notification_gateway.dart` ids and the Kotlin unit test.
- **Deep links**: `GoalTarget`, `ForecastTarget`, `RecapTarget` only push read-only screens; ids pass `[A-Za-z0-9_-]{1,64}`; nothing writes (only `MarkPaidTarget` writes and it still goes through `payAfterGate`). **App lock**: `AppLockGate` (main.dart:175) wraps the router's navigator in an `Offstage`, so a screen pushed while locked is built but not visible until unlock. The same is true of the existing Backup target. No financial screen is visible before unlock. Residual: T-395 m-3 (the recap is built, so marked seen, while locked).
- **Goal toggle without producer**: rate minor, hide or follow-up (m-1).

---

## T-398 — Ask Zaghlol: goal left, fees paid, tightest day — CHANGES_REQUESTED

### Acceptance criteria
Grammar and parser: `ask_parser_test` (+141 lines) and `ask_plan_ahead.tsv` (57 phrases, ar and en). Engine, text, gates, privacy: `ask_plan_ahead_test`, `ask_screen_test`. AC1 (no helper call) and AC2 (no goal name outside the phone) are mapped; AC2's "negative proof" is only partly meaningful (see P-2). PASS with the findings below.

### Findings
| # | Severity | File:line | Issue | Required change |
|---|----------|-----------|-------|-----------------|
| M-1 | **major** | `ask/data/ask_providers.dart:39-54` | `_goalFigures` builds each `AskGoalFigure` from `buildGoalView(... entries ...)` and never passes `savedOverride`/`counted`, so `saved` is the sum of entries. T-396 made every goal screen use `repo.savedState` (a goal linked to an account saves the balance; a goal linked to a hidden account is 0 and "Not counted"). For a linked goal Ask therefore answers with the wrong money figure ("X to go", often the full target) and different from S-40/S-48. Wrong money answer. | Use `repo.savedState(r.id)` (as `_build` in `goals_ui_providers.dart` does), or share that builder; for `counted == false` answer with the "not counted" line. Add a test with a linked goal. About 15 lines + 1 test. |
| m-1 | minor | `ask/presentation/ask_screen.dart:635-668` | The chip row grew from 3 to 6 on the empty state (spend, top merchants, dues, goal, fees, tightest); the goal chip text embeds the goal name. It is a horizontal `SingleChildScrollView` with unconstrained chip width, so nothing can overflow at 130 % text or on small screens; the long labels ("How much did I pay in fees this month?") make the chips wide and the last ones are off-screen until scrolled. A very long goal name makes a very wide chip. | Cap chip label width (maxLines 1, ellipsis, `maxWidth` about 280) for the goal chip. Follow-up. |
| m-2 | minor | `ask_grammar.dart:228` (`Cue('اقل يوم', 110)`) | "اقل يوم صرفت فيه" (the day I spent least) parses to `tightestDay`. Probe results otherwise good (see below). | Lower the cue or require a forecast word. Follow-up. |
| m-3 | minor | `ask_parser.dart:135` | A goal named like a category ("Travel") steals "how much left for travel" from the budget cue; and "how much did I spend on fees" (English, with a "Bank fees" category) goes to `spend`, the Arabic "صرفت كام على الرسوم" to `feesPaid`. Both answers are reasonable but inconsistent. | None; note for the copy owner. |
| P-1 | Low (privacy) | `llm_ask_flow.dart:200-205`, `mask_models.dart:123-127` | Fallback path: if a question that mentions a goal name is *not* claimed by the new grammar (e.g. "can I afford Umrah Trip on my salary"), `local()` returns `AskFallbackAnswer` and the flow sends it to the backend helper. `MaskSources` has accounts, institutions and merchants only, so a goal name in that text goes out unmasked (numbers are scrubbed by `ClientScrub`; the consent sheet shows the exact text first). This existed before the batch (goals shipped earlier), but this batch makes goal names a first-class entity without adding them to the masker. | Add goal names to `MaskSources`/`MaskSourcesDrift.load` so they become placeholders (follow-up, owner T-34x lane). Not before merge. |
| P-2 | Info | `ask_plan_ahead_test.dart:432-463` | The negative proof's last half is tautological (an unrelated question through the masker with empty sources). The real protection is structural (see below), proven by AC1 (zero client calls, zero source loads for the six phrasings). | None. |

### Answers (Q1, privacy)
- **The three questions** never reach the helper: all return a non-fallback answer (including the gated/empty cases, which are `AskNoDataAnswer`, not `AskFallbackAnswer`), so `LlmAskFlow.ask` yields `AskLlmLocal` and returns before `scrub`, `sources()` or the client. AC1 asserts `client.calls == 0` and `sourceLoads == 0` for six phrasings with the feature on and off.
- **Goal name, fee figure, forecast figure**: goal names live only in `AskEntities.goals` (built in `askEngineProvider` via `loadAskEntities(goals: ...)`) and in the on-phone `AskGoalFigure`/`AskGoalLeftAnswer`. The plan executor's entity loader (`llm_ask_providers.dart:130`) and `MaskSourcesDrift.load` are called without goals; `PlanExecutor`, `PlanValidator` and `facts` have no goal, fee or forecast fields. `AskGoalFigure`/answers/`AskRequest` have redacted or non-name `toString`s. Fee and forecast figures exist only in the local answer. No logging added in the diff. Only exception: P-1 (an unclaimed question that contains a goal name, after consent).
- **Grammar stealing**: parsing suite passes (2332). I also probed 30 phrases with goal/category entities: the existing intents (`budgetRemaining`, `accountBalance`, `spend`, `savings`, `comparePeriods`, `topMerchants`) stay as before; the only odd ones are m-2 and m-3.
- **Per currency, gold, hide-amounts, digits**: fees and tightest day are one line per currency, sorted by code, never summed (`_perCurrency`). Goals are one line each in their own unit; gold shows grams from milligrams ints with ٫ under Arabic-Indic digits; hidden amounts mask grams and money, percent stays; digits follow `digits.render`. Tightest day always says "≈" and uses the "short" wording for a negative figure.
- **Chip row overflow**: none (scrollable); see m-1.
- **Gates**: goals/forecast off or a missing source -> "can't answer that yet" locally (not the helper).

---

## Cross-task (Q5)
- **Home order** (Home screen): hero -> contextual cards (suggestion/goal question, app-lock offer, finish-setup card, account-review tip) -> recap banner -> salary row -> LLM-category card -> review pill -> next-due strip -> streak card. It is sane and all are in one `ListView` Column, so no overflow. It differs from UX-D-09's order (review pill before finish-setup, goal question after the streak); the deviation table covers the cap only. Nit.
- **Provider clashes**: `TransactionsChanged` now has listeners from streak, recap notice (new), cycle wiring, salary and fees. They are independent and each coalesces itself; the only cost issue is T-395 m-1. No setting-key clash (`recap.notice_period` is new and unique; `streakShowProvider` is a shared provider now). ARB keys: ar/en match, gen-l10n clean, no duplicates.
- **Lead glue**: `openRecapFromNotification` is right, but it relies on T-395 M-1 being fixed to open a freshly created recap.

---

## Fix-round brief (by lane)

| Lane | Items | Size |
|------|-------|------|
| UI lane (T-395) | **M-1** invalidate `recapPeriodsProvider` after `builder.run()` + test (before merge). Optional: m-2 skip empty-name merchant card | about 5-10 lines + 1 test; Lead delta check |
| Ask lane (T-398) | **M-1** use `savedState`/`counted` in `_goalFigures` + a linked-goal test (before merge) | about 15 lines + 1 test; Lead delta check |
| Follow-ups (FU, not blocking) | T-395 m-1 debounce, m-3 mark-seen while locked; T-396 m-1 "Setup complete", m-3 gate gold edit; T-397 m-1 hide goals toggle, m-2 diag code, m-3 gate provider, m-5 cancel on toggle off; T-398 P-1 mask goal names, m-1 chip width cap, m-2 grammar cue | each under 40 lines |

Blocker count 0; major 2 (T-395 M-1, T-398 M-1); privacy Medium or higher: 0.

## Lead delta check (2026-12-04)

- T-395 M-1 (`fix/m10-5-recap` 12ac9322, 3 lib lines + 1 test): `recapResumeProvider` invalidates `recapPeriodsProvider` after `builder.run()`. Lead read the delta; the builder showed the new test red with the lib change stashed. **CLOSED.** m-3 (seen while locked) left as FU-525.
- T-398 M-1 (`fix/m10-5-ask` d79a6882, ~14 lib lines + 2 tests): Ask goal figures go through `buildGoalViewFor` (the function the goal screens use, `savedState` inside); a hidden linked account answers with the not-counted line. Lead read the delta; both tests were red against the old call (`Expected 123400, actual 0`). **CLOSED.**
- Lead glue `openRecapFromNotification` → `openRecap`: reviewed above; works with the M-1 fix.
- Merged tree before the fixes: analyze and lints clean, focused suites 1294 passed; reviewer 3516 app + 2332 parsing passed; fix suites 362 and 417 passed. Goldens regenerated on GitHub from the merged tree (modified: `home_cards`, `notifications_settings`, `settings_preferences`).
- Minors and nits: FU-525…FU-534 in `docs/implementation-status.md`.

**Batch verdict: APPROVED** (T-395, T-396, T-397, T-398).
