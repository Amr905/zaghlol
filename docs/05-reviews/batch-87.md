# Batch 87 review (T-306 C3, T-307 C2, fix 9ba73c046)

Reviewer: code-reviewer (Opus). Diff: `origin/main...origin/batch/2026-11-29-87`. Tests were run, not read in full.

## Verdicts

| Task | Verdict |
|------|---------|
| T-306 core roles + `ZHaptics.ui` | CHANGES_REQUESTED (F1) |
| T-307 feature screens | CHANGES_REQUESTED (F1, F2) |

Checks: `flutter analyze` clean. `flutter test -x golden test/core/ui`: 130 pass. `test/features`: 2533 + 661 + 1153 pass across three runs, 0 failures. The full-folder run timed out at 590 s inside `backup/crypto/streaming_test.dart`, and a bigger split also timed out, so I split it. Not run to completion: `test/features/{backup, insights, ingestion, mascot, notifications, onboarding, catalog_sync, gold, share_cards, widgets_bridge, zakah, money, widgets, account, b53}` (backup was partly covered).

Policy checked: no navigation haptic on list rows or back, «الاهتزاز» off silences all roles (`ui` returns before play, covered by tests), destructive menu tap plus dialog confirm both `warning` (intended). Roles replace the component default correctly when the handler plays one synchronously: Save with failed sync validation plays only `error`, not `error` plus confirm.

## Findings

### F1 (major, T-306 design, hits T-307 saves): the component default fires before an async handler has an outcome
`z_haptics.dart` `withDefault` (about lines 150-165). `ZButton` passes `onPressed` as a `VoidCallback`, so an `async` handler returns at its first `await`. `_seq` is unchanged and the role is played on the next frame, about 16 ms after the tap, whatever the result. This has three consequences:

1. **A failed save feels like success.** Handler passes its sync checks, awaits the DB, throws, shows the banner. `confirm` (`saved` pattern) already played and nothing replaces it. Concrete inputs (all `ZButton(haptic: ZHaptic.medium)`):
   - `transactions/presentation/edit/transaction_edit_screen.dart:694` (handler `_save` at :278): valid form, then `SafeException` (`_failed` banner, about :418). Also the duplicate-scan "cancel" path (`_confirmNotDuplicate` -> `return`, about :383) and `_saveSalary` returning false (:390). The user sees no save and felt `confirm`.
   - `budget/presentation/edit_budgets_screen.dart:467` (`_save` :247, catch at about :268, `_saveFailed`).
   - `categorization/presentation/category_edit_screen.dart:219` (`_save` :93, `on Object` branch, `_failed`).
   - `recurring/presentation/bill_edit_screen.dart:433` (`_save` :168, catch -> `_saveFailed`).
   - `wealth/presentation/add_asset_screen.dart:182` (`_save` :75, catch -> `_failed`).
   - `transfers/presentation/exchange_entry_screen.dart:394` (`_save` :152, catch -> `exchangeEntryFailed` snackbar).
   - `transfers/presentation/split_sheet.dart:325` (`_save` :113) and `assign_sheet.dart:159` (`_save` :104): `errorMessage(l, e)` after the await.
2. **Double `confirm` on success.** The default `confirm` plays at about 16 ms, then the handler's own `confirm` plays after the write (`edit_budgets_screen.dart:264`, `bill_edit_screen.dart:201`, `add_asset_screen.dart:107`, `category_edit_screen.dart:130`, `exchange_entry_screen.dart:187`, `split_sheet.dart:138`, `assign_sheet.dart:124`). `saved` is debounced for 80 ms only, so any write slower than about 65 ms (SQLCipher plus invalidate) plays the 2-thump pattern twice. On a new transaction the Saved toast (`z_saved_toast.dart:96`, awaits `savedToastBudgetLine` first) plays the `saved` pattern a second time.
3. **Tap plus confirm (different roles, so the debounce does not hide it).** Default-haptic `ZButton`s whose async handler plays `confirm` or `error` after an await: `capture/presentation/template_builder_screen.dart:327` (`_save` :120: `await save()`, then `error` at :123 or `confirm` at :125) and `wealth/presentation/net_worth_breakdown_screen.dart:690` (`_save` :598, `confirm` at :622). A tap click plays first and the result pattern follows.

Required change: make the fallback wait for the outcome. For example `withDefault(role, FutureOr<void> Function()? handler)`. If the handler returns a `Future`, await it. Play the role only if no `ui`/`play` fired and the future completed without throwing. Otherwise play nothing, or `error` on a throw. Have `ZButton` pass the Future through (`onPressed` is `VoidCallback`, so it needs `FutureOr<void> Function()` or an `onPressedAsync`). Alternatively drop the default `confirm` for `ZHaptic.medium` and require handlers to play it. Either way the Saves above must play exactly one of {`error`, `confirm`} or nothing, decided after the outcome. Add tests: a `ZButton` with an async handler that (a) throws, (b) plays `confirm` after a `Future.delayed`, (c) validates after an await and plays `error`. Assert a single play with the right role. The existing tests only use sync handlers. Add an async-save widget test on one real screen (for example edit budgets with a throwing saver).

### F2 (major, T-307): Save with no failure haptic at all
`salary/presentation/salary_settings.dart:95-103` / `:193`. `ZButton(haptic: medium, onPressed: _save)`. When the amount or day is invalid, `_save` only sets `_invalid` and returns. No `error` plays, so the fallback `confirm` plays on a rejected save. Example input: amount `abc` or day `45`. The file is not in the T-307 diff and is missing from its table. Required change: play `ZUiHaptic.error` at :101, and make `_save` play `confirm` on success per F1.

### F3 (minor, T-307): `confirm` on buttons that navigate
`haptic: ZHaptic.medium` (kept from the old `medium()`) now plays the `saved` pattern when the button only opens something. Policy: no haptic on navigation, and `confirm` only for the final Save.
- `budget/presentation/budget_screen.dart:318` ("set budget", `onSet` opens the editor).
- `home/presentation/home_widgets.dart:140` (set budget hint).
- `ingestion/presentation/review/review_screen.dart:1256` (exchange jump "Yes" opens the exchange entry).
- `ingestion/presentation/review/review_screen.dart:1316` (old due "Remove", a delete: should be `warning`, so use `variant: destructive`).
Required change: use the default tap (drop `haptic: medium`) for the first three.

### F4 (minor, T-307): review swipe accept plays `confirm` before the outcome
`ingestion/presentation/review/review_screen.dart:306-312` plays `confirm` and then `await _now(() => _accept(card))`. If the accept fails, the user already felt success. Move it after the awaited accept succeeds, or accept the risk and note it.

### F5 (minor, T-306): `ZChip` re-tap and ordering
`core/ui/z_chip.dart:39-43` plays `selection` before `onTap` even when the chip is already selected. `ZSegmented` guards this (`z_segmented.dart:48`). Chips that open a sheet (filter chips) tick as well. Required change: skip the tick when `selected` and the chip is a choice. Optional.

### F6 (nit): `_seq` is global
`ui`/`play` bump `_seq` before the `enabled` check and before debounce, so an unrelated haptic in the one-frame window (for example the mascot `oops` from `working_bird.dart:38`) cancels a component's default. Harmless, but the comment should say so.

### F7 (nit): cards with a duplicate
`accounts/presentation/edit_card/card_details_screen.dart` (`r.duplicateOf != null` branch, about :196) is a blocked save after an await and plays nothing. A blocked action should play `error`. Not wrong (no false success: the button is a `TextButton` with no default), but inconsistent with the table.

## Scope and architecture
- T-306: `core/ui` plus tests plus design doc plus the task file. No double calls are left inside shared components (`ZHideAmountsButton` now uses `toggle`). Old helpers route through `ui`. No `features/**` edits from T-306 except what T-307 owns. OK.
- T-307: only `features/**`, tests and docs. The feature `tap` additions are all on raw Material buttons (`TextButton`, `FilledButton`, `IconButton`), not on `ZButton`, so none doubles a `ZButton` default tap. No new strings, no logging, no `double` money. A grep for `ZHaptics.ui` inside `ZButton`/`ZChip` handlers found no same-role or cross-role double apart from F1.
- Negative proofs: none required (C3/C2).

## Test assessment
- `z_haptics_test.dart` covers the role beats, 80 ms debounce, off and reduce-motion, `ZButton` variants, chip/segmented/switcher, shell tab/Add. All sync handlers, hence F1 is not caught.
- `haptics_roles_test.dart` covers 5 representative cases (validation error, long press, delete confirm, switch, off). The AC asks for "Add transaction save + validation error": only the error half is covered. No successful async save is tested for single play.
- No golden changes were needed (no visual change).

## Follow-ups
- FU-408: F1 (async-aware `withDefault`, tests) - owner: T-306 fix lane, before merge.
- FU-409: F2 salary settings error haptic - T-307 fix lane, before merge.
- FU-410: F3 navigation buttons using `confirm`, and the old-due Remove warning - T-307.
- FU-411: F4, F5, F7 - low priority.

## Required before merge
F1 and F2. They touch user-facing feedback on saves, not money data, so one fix lane should be enough. A Lead delta check would do if the F1 change is about 30 lines or fewer with a failing-first test.

## Delta re-review (fix87)

Scope: `git diff aba955ea8 58523d664`. `flutter analyze`: no issues. Tests (`-x golden`, scoped dirs): 828 passed, 0 failed.

### Verdicts
- T-306: APPROVED
- T-307: APPROVED (one minor, FU-412)

### Checks
- Failed write then `confirm`: not possible on the touched paths. Each catch now plays `error` before returning, `_seq` moves, and `withDefault` skips the fallback. An async throw that no handler caught plays `error` instead of `confirm` (the `failed` branch).
- Double play on success: none. Screens that play `confirm` themselves (bill_edit, category_edit, exchange_entry) bump `_seq`, so the fallback stays silent. Screens that play nothing (salary_settings) get exactly one `confirm` after the Future completes.
- Salary F2: invalid input plays `error` and returns, so no `confirm`.
- Never-completing Future: the default simply never plays. The closure is held until the Future is collected, which is no leak beyond the Future itself. ZButton `loading`/`enabled` are unchanged: `_tap` still calls `withDefault` and `_enabled` is untouched. The Semantics `onTap` now wraps `onPressed!()` and skips haptics, as before.
- Sync throw: plays `error`, then rethrows. Caller behaviour is unchanged.

### Findings
- **minor (FU-412)** `z_haptics.dart` ~L176 (`catch (_) { failed = true; }`): an async throw from a Future-returning handler is now swallowed. Before, `onPressed: _save` or `unawaited(_save())` left it uncaught, so it reached `PlatformDispatcher.onError`, which records a diag event (`early_error_handlers.dart:41`, `diag_error_handlers.dart:52`). Concrete input: `salary_settings._save` and `_remove` have no try/catch. If `service.setPlan` throws, the user now feels `error`, but the local diagnostics lose the event. Nothing is shown to the user in either version. Fix: after playing `error`, rethrow in the async branch (`Error.throwWithStackTrace` inside the unawaited closure, or `Zone.current.handleUncaughtError`). That restores the old reporting.
- **nit (FU-413)** `bill_edit_screen.dart:375` (`onPressed: _pickDate`, a secondary button that returns the `showDatePicker` Future): the fallback `tap` now plays when the picker closes, not on press. Only the timing of one light haptic changes. Use `haptic: ZHaptic.none` or a sync wrapper if wanted.
- **nit (FU-414)**: while an async handler is pending, any unrelated `ui`/`play` haptic, such as a ZChip tap in a long save, suppresses the fallback. This is acceptable, because the screen's own role wins by design.

No blocker or major findings. No call site was found that relied on the old uncaught-error path other than the salary sheet in FU-412.
