# Batch review m12-1 (`batch/2026-12-08-m12-1`)

Reviewer: code-reviewer (Opus). Scope: `git diff origin/main...batch/2026-12-08-m12-1`, tasks T-423, T-424, T-425, T-426, T-428, T-430, T-431 (T-427, T-429, T-432..434 are task files only, not in this batch). Production diff read in full; only the riskiest tests read. Run: `percent_format_test.dart`, `goal_alerts_test.dart` (12 pass). Full suite left to the Lead. No raw SMS, no backend call, no `double` money and no new logging found in any task.

| Task | Class | Verdict |
|------|-------|---------|
| T-423 | C3 | APPROVED |
| T-424 | C2 | CHANGES_REQUESTED (one major, deferrable under sprint rules) |
| T-425 | C2 | APPROVED |
| T-426 | C2 | APPROVED |
| T-428 | C2 | APPROVED |
| T-430 | C2 | CHANGES_REQUESTED |
| T-431 | C3 | CHANGES_REQUESTED |

## T-423 Goal alerts: APPROVED

Logic traced (`goals/application/goal_alerts.dart`): baseline row per goal marks passed milestones silently (no back-fill); afterwards the highest unfired milestone is sent once and lower ones are marked after an accepted outcome; fired rows persist, so a drop and rise never repeats. Behind note: active, dated, `behind`, at least 7 days old, period `behind-YYYY-MM` gives once per month through the service dedupe. Reached or archived goals, goals without a date and hidden-account goals are skipped. Redacted text carries no name and no amount. Route `/goals/<id>`. Wired into the housekeeping list with the `restoreWaiting` guard. AC to test map: `goal_alerts_test.dart` covers each AC bullet at runner level (checked by running it).

- minor `goal_alerts_providers.dart:~29`: `if (!goalsEnabledProvider) return;` runs before the baseline step, so the design note's "mark baseline even with the switch off" is not what the code does. Net effect is fine (goals get a baseline when the switch goes on, nothing is back-filled), but a milestone crossed while the switch is off is never announced. Acceptable; update the note or leave it.
- minor: no test covers the provider wiring (switch off in the real `NotificationService`, the `digits.render('$percent%')` text). The runner tests use fakes. Follow-up.

## T-424 Arabic percent sign: CHANGES_REQUESTED

Production: `DigitsMode.render` now maps `%` to `٪`, and the new `DigitsMode.percent` formats `٣١٪`, `-٥٪`, `٠٫٥٪` and Western `31%`. Ask answer text, the transaction detail "how read" line and `commonProgressPercent` (now a pass-through of a formatted string, both ARBs) go through it. The formatter AC is met (`percent_format_test.dart`, passes). Remaining call sites use `render('$p%')`, which now yields `٪`.

- major (AC) `app/test/...`: AC2 asks for `ar` widget tests on the Categories tab rows, the S-29 tip, the S-21 compare tooltip, S-27 fees and the Overview, asserting no ASCII `%` on screen. None were added (only formatter, ask and edit-budgets tests). Required: add at least one `ar` widget test per surface, or the Lead accepts it as a follow-up. This is not money, security, privacy or data, so under SPRINT rules it may be deferred.
- minor `charts/chart_card.dart:394`: the Semantics fallback `'${(p.fraction * 100).round()}%'` is ASCII digits and ASCII `%`. Route it through `digits.percent`.
- minor `app_en.arb:3660` / `app_ar.arb:7419` `wealthAssetErrorRate`: still a literal `%` / `٪` next to `{max}`. The task asked for the placeholder to take a formatted percentage. In `ar` with Western digits mode the `٪` is wrong. Convert it like `commonProgressPercent`.
- minor: copy deck not updated for `common_progressPercent` (now no sign) and for `transactionsListFilterUncategorized` («من غير تصنيف»).
- Goldens: the report does not list changed goldens. Lead regenerates on GitHub.

## T-425 Charts: APPROVED

- Row bars: `chart_bodies.dart:~1061` `heightFactor: 1` fixes the zero-height fill (test `chart_fixes_t425_test.dart`).
- Compare tooltip: a zero `then` uses `chartMoneyExact`.
- Axis labels: `CompareAxisLabel` breaks at word boundaries only, two lines, ellipsis. Measuring with `TextPainter` honours the text scaler and direction.
- Chips: `chart_ask_row.dart` wraps up to 4 lines, no ellipsis; the Ask goal chip cap is untouched.
- One-sided compare: two new calm strings in both ARBs (`compare_section.dart`). Both-empty still returns null.
- Uncategorised: `null` category id now reads «من غير تصنيف» in the donut, chart detail and charts screen; `isOther` is the only path to «تانية».
- minor `compare_section.dart:~356`: the zero prints `٠٫٠٠ ج.م`; the task asked for `٠ ج.م`. A deliberate choice (comment in `chart_format.dart`), but it deviates from the task text. Confirm with the Lead or the design. "Gone" (now = 0) was not changed in this diff.
- minor: `insightsCompareLineNothingThen` and `insightsCompareLineNothingNow` are missing from `docs/02-design/copy-deck.md`, as the builder suspected. The task required them.
- Goldens: none listed. Likely changes in compare and ask-chip goldens; the Lead regenerates them.

## T-426 Recaps, recap viewer, streak: APPROVED

- `RecapsRow` moved from `charts_screen.dart` to the foot of `trends_tab.dart`. Test in `trends_tab_test.dart`.
- `recap_open.dart` captures the root navigator before the first await, so there is no use of `context` after the async gap. The notification path calls the same `openRecap`. Test in `recap_entry_points_test.dart`.
- Streak: the card was already wired to `showStreakInfo` (`home_plan_cards.dart:127`). Only the screen-reader hint was added; I could not find a defect either. This follows the builder's note that it was not reproducible. Keep an eye on the next device run.
- minor: `homeStreakTapHint` is missing from the copy deck.
- nit `home_plan_cards.dart:~158`: `Semantics(button, container, hint)` wraps `ZCard(onTap)`, which may already expose a button node. Possible duplicate semantics; confirm in the a11y test.
- nit: `openRecapList` also moved to the root navigator, which hides the tab bar for the list. Consistent, but not in the task text.

## T-428 Goals: APPROVED

- Gold wording: `moneyGoalGoldLine` is one string (ar «دهب عيار {karat} · {grams}»); the tier badge is removed from `GoalCard` and the S-49 type segment. Test: "gold goal has no tier badge and one sentence", ar and en.
- Target year: `GoalFmt.goalDate` shows the year when it is not the current one, used on the detail screen. Tests for both cases.
- Edit pre-fill: `editNumberText` groups the number, drops needless `.00` and uses the user's digits; `_parse` accepts a grouped `1,234.5` and the `٬` input. Currency suffix removed from the target field. Pre-fill moved to `didChangeDependencies` behind a guard. A save-unchanged test exists.
- Archived: `buildGoalView` no longer sets a standing for archived goals. Test exists.
- minor: the "11/30" date item is not touched in the diff. The form shows `monthYear`, so the quoted text is probably the date picker. Confirm on a device.
- nit: the Free-user lock cue on the gram segment (previously the Gold badge) is gone; the paywall still opens on tap (existing test). Acceptable per task text.
- minor: the new string `moneyGoalGoldLine` is in the copy deck; the other changes need no new strings.

## T-430 Category page and Home: CHANGES_REQUESTED

Fine: S-29 "Set budget" opens the editor with the category field focused (`edit_budgets_screen.dart`, test added); a budget only in another currency now shows the count tile (`budgetInOtherCurrency`); the budget label avoids the bar value rects (`budgetLabelTop`, painter test).

- major `transaction_detail_screen.dart:281, 739, 1232`, `edit/transaction_edit_screen.dart:176, 324, 485`, `instapay_title.dart:38`: Home feed (`home_widgets.dart:418`) and the list (`txn_row.dart:177`) now read `merchantRaw ?? merchantNorm`, but the detail title, the "how read" line, the edit prefill and the InstaPay title still read `merchantNorm ?? merchantRaw`. The result is "Talabat" in the list and "talabat" one tap later, the same inconsistency the task asked to remove ("same display name everywhere"). `merchantRaw` is the parser's merchant display field (`ingest_raw_messages.dart:1265`, `f.merchant?.display`) and a user edit writes `merchantRaw` and clears `merchantNorm` (`drift_transaction_repository.dart:211`), so it is a clean name, not an SMS fragment, and raw-first is right. Required: switch those call sites to one shared helper (raw first). The edit screen's "unchanged" comparison at `:324` must use the same value as the prefill at `:176`, or an unchanged field is saved as an edit.
- major `home_cards_view.dart:~60`: `.take(2)` counts the account-review tip (`AccountReviewHomeTip`) and the app-lock offer as prompts. UX §11.1 UX-D-09 names the prompt types as payday suggestion, finish-setup, goal question and backup suggestion, and puts the review pill separately before finish-setup; D-99 says the tip stays while a review is pending. With a suggestion and finish-setup showing, the review tip is dropped. `home_mascot_slot.dart:~161` also hides the whole `HomeContextualCards` (including the review tip and the payday-auto banner) when the mascot banner shows. Required: keep the review tip and the auto-payday banner outside the two-card cap and outside the banner-or-cards rule, or confirm that dropping them is intended.
- minor `home_cards_view.dart:~63`: the order is suggestion (including the goal question), finish-setup, app-lock, review. The spec order puts finish-setup before the goal question. Make the goal question follow finish-setup.
- Copy deck: no new strings; none needed.

## T-431 Savings transfers are not places: CHANGES_REQUESTED

The one shared condition is `chart_repository.dart:1151` in `_rankedMerchants`. Top places, compare on Top places, `merchantTotals`, `topMerchants` (Ask, card detail), `otherMerchants` and the S-29 place list all go through it; the recap builder has the same filter (`recap_builder.dart:197`). Totals and categories are untouched. The test (`savings_places_test.dart`, real encrypted DB) pins the donut total, the Savings slice and cash-flow spend. Core AC met.

- major `category_page_providers.dart:~170-205`: on the Savings category page itself, `merchantTotals(categoryId: 'sys:savings')` is now empty, so `rest = slice - 0 - noPlace` equals the whole slice and `category_page_screen.dart:663` renders an "Other places" row with the entire Savings amount. This is a new wrong-looking figure on S-29. Required: special-case `sys:savings` like `sys:cash` (no places, no "other") in the provider, plus a test on the page.
- minor `chart_repository.dart:1605` `personalInflationIndex` groups merchants without the filter. Out of the task's list of place rankings, but a "Transfer to savings" price series is possible. Follow-up.
- minor: the "transfers to the user's own accounts" part of the task relies on `is_internal` being excluded by `_spend`. Not tested here. Follow-up.

## Blockers and majors

- Blockers: none.
- T-424 major (deferrable): missing `ar` widget tests for the percent surfaces.
- T-430 major: detail, edit and InstaPay titles still norm-first (list and Home raw-first).
- T-430 major: review tip and auto-payday banner dropped by the take(2) cap and the mascot rule.
- T-431 major: Savings category page shows an "Other places" row equal to the whole slice.

## Delta re-review (fix commit 63e9734f)

Scope: `git diff 7cadea6a..fix/m12-1`. Touched test files run: 141 pass.

### T-430 — APPROVED
- Merchant name: `merchantDisplayName(raw, norm)` (raw first, blank-safe) is now used in the txn row, Home feed row, detail (title, category-remember, "how read"), edit (field, dirty check, duplicate dialog) and the InstaPay title. Resolved.
- Home prompts: review tip and auto-payday banner are pinned outside the two-card cap. The prompt cards are hidden while the mascot banner shows (`pinnedOnly`), but the pinned items stay. Finish-setup now comes before the goal question. Resolved. Tests cover tip plus two prompts, the order, and pinned-only.
- Gaps (all minor, not blocking):
  - minor: no Home feed or detail widget test for the merchant name. The helper, the edit screen and the InstaPay title are tested.
  - minor: the auto-payday banner has no test for its pinned behaviour. The code path mirrors the tested review tip.
  - nit: `drift_transfers_sheet_port.dart:46` still reads norm first. It is outside the listed surfaces. Follow-up.
  - nit: the new imports are placed above the `package:` imports in a few files. Style only.

### T-431 — APPROVED
- `sys:savings` is special-cased like Cash in `categoryPagePlacesProvider` (no rows, no "other", `cashNote` false) and in the tip provider. Provider test added. Resolved.
- Gap (minor): the new `rows.isEmpty` guard in `category_page_screen.dart` has no widget test. It is a trivial `SizedBox.shrink` and is covered indirectly by the provider test.
- The Arabic `٪` test expectations are updated and pass. Copy deck entries are added.

### T-424
Major deferred to a follow-up by the Lead. Not re-reviewed.

Remaining blockers or majors: none.
