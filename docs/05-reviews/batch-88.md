# Batch 88 review (T-308, C2, Sonnet reviewer scope)

Verdict: **APPROVED** (no blocker or major).

Checks run in `app/`: `flutter analyze` clean; `flutter test -x golden test/core/ui test/features/accounts test/features/ingestion/presentation test/features/mascot test/features/recurring test/features/haptics_roles_test.dart` = 570 passed, 0 failed.

## T-308

### Specific questions
- `Zone.current.handleUncaughtError` (z_haptics.dart:~187): `main.dart` has no `runZonedGuarded`; the app runs in the root zone, so the error reaches `PlatformDispatcher.onError` (`diag_error_handlers.dart:52`). That handler records only `DiagCodes.uncaughtError` plus a code for `SafeException`, with no message or stack, and returns `true` in release. Result: no crash, no error screen. In debug (`debugPassThrough`) the engine prints to the console only. The haptics code adds no data: it passes the same error object the handler already inspects. A handler that throws a message containing SMS text or amounts is not logged, because only the type or code is read. OK.
- `_now` returning bool (review_screen.dart:122): the `_now` calls at 324 (`unawaited`) and 460-509 (`onConfirm: () => _now(...)`) are accepted by analyze, since the callbacks are void-returning. The only behaviour change is swipe-accept playing `error` instead of `confirm` on failure (line 310-311). The snackbar path is unchanged.
- Bird shrink `min(170, h / textScale * 0.4)` (payday_sheet.dart:~107): 320x568 gives 170 (1x), 170 (1.3x, 175 capped) and 113 (2x). 390x844 gives 170 at all three (2x = 169). The box is a fixed square derived from the same value as the avatar, so the bird itself cannot overflow. The 2x/320x568 test passes with the title inside the sheet.

### Findings
- **nit** z_haptics.dart:~192: empty `if (failed) { } else if (role != null)` block is left over from the move of `ui(error)`. Replace it with `if (!failed && role != null)`.
- **nit** payday_sheet.dart:1: `import 'dart:math' as math;` sits above the file's header comment. Move it into the import block.
- **nit** payday_sheet_test.dart (2x test): only 320x568 at 2x is tested. The 1.3x case and the 390x844 case from the brief are not asserted (they pass by the formula above). The visibility assert is only that the title rect lies within the sheet, which does not prove it is not scrolled out.
- **nit** card_details_screen.dart:194: the duplicate path plays `error` with no test. Cheap to add.

### Follow-ups
- FU-415 (nit): tidy the empty branch and import placement above; add 1.3x and 390x844 cases and a card-duplicate haptic test.

AC to test map: 1 `z_haptics_test` (async throw reported), 2 `bill_edit` press test within recurring tests, 3 `review_screen_test` failed swipe, 4 `payday_sheet_test` 2x. All pass.
