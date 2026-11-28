# Batch 86 review (T-304 C3, T-305 C2)

Reviewer: code-reviewer (Sonnet). Diff `origin/main...HEAD`, production code read in full. `flutter analyze`: no issues. `flutter test -x golden test/features/mascot test/app test/core/ui`: 324 passed, 0 failed. Goldens not run (excluded by request).

## T-304 Home bird tap: APPROVED

- Haptic: `ZHaptics.play(birdTap)` is called once in `_tap` (mascot_moments.dart `_tap`), not in build or on a timer. Only call site; no double fire.
- Timer: `_back` is cancelled at the start of each tap; `dispose` cancels it (existing); the callback checks `mounted`.
- Reactions: `tap, proud, shocked, professor, saved` are all one-offs (0.8 to 1.4 s in the motion table). Consecutive indices differ, so the state number always changes between taps. If the base moment equals the reaction (e.g. a smart tip showing `professor`), the same-value replay path in rive_mascot.dart covers it.
- Reduce motion: unchanged. `ZaghlolAvatar` still renders the still pose; the reaction only changes the moment passed in.
- Rive replay: two `endOfFrame` waits; the `_disposed` and `gen` guards are kept after the second await. Correct.
- Other users: `ZaghlolTapBubble` is used only by `home_mascot_slot.dart` (two sites, both the Home bird). No other screen is affected.

Findings
- nit: mascot_moments.dart `_tap`: the haptic is not skipped when reduce motion is on. Haptics are a separate channel and the task does not require skipping, so this is informational only. No action.

## T-305 Payday sheet: APPROVED

- Layout order is bird, title, amount, per-day, buttons. The bird box is a centred 170 `SizedBox.square`; the coin overlay is `Positioned.fill` in the same box.
- Parity with `ZSheetBody`: bottom padding uses `viewInsetsOf.bottom`. A `Flexible` plus `SingleChildScrollView` holds the content, with the same horizontal `ZSpacing.xl` padding. Buttons sit outside the scroll area with `ZSpacing.lg` padding. All of this matches.
- Screen-reader order: the bird comes first, then the title (`header: true`), then the amount (live region), then the per-day line and the buttons. The title is no longer announced before the bird. This is the intended Design B order.
- Differences from `ZSheetBody`, both intended: there is no top padding above the bird beyond `ZSpacing.sm`, and the title is no longer a separate slot above the scroll area. On a very short viewport or with a large font scale the title now scrolls with the content instead of staying pinned. The buttons stay visible.

Findings
- minor FU-406: payday_sheet.dart `content`: the title scrolls away on small screens or at 2x text scale. Input: 320x480 viewport with the keyboard open. Acceptable, since the sheet has no inputs. Optional: add a 2x text-scale test.
- nit FU-407: payday_sheet.dart `_birdBox` has no doc comment.

## Blockers / majors
None.

## Follow-ups
- FU-406 payday title scrolls with content at small heights or large text scale (minor).
- FU-407 doc comment on `_birdBox` (nit).
