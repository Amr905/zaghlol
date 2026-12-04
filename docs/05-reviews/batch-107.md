# Batch 107 review

Reviewer: code-reviewer (Opus), code + privacy. Scope: `git diff origin/main...HEAD`. Voice tests run: `flutter test -x golden test/features/voice` (53 passed).

## T-406 — Voice input waits longer and listens longer (C3)

**Verdict: CHANGES_REQUESTED** (1 major)

Traced: timers (start 8 s, pause 4 s, cap 90 s, hint 2 s, restart 200 ms), session ids, `_userStopped`, `_finish` guard, port reset of `_ended`/`_heard` per `start()`, dispose, ARB.

### Findings

| # | Sev | Where | Issue | Required change |
|---|-----|-------|-------|-----------------|
| 1 | major | `voice_controller.dart` `_listen` (~L185-188) | The 8 s start window and the 90 s cap are armed **before** `_startEngine` awaits `port.start()`. `start()` includes `_ensureInit()`, which shows the OS mic-permission dialog on first use and can take seconds on a cold recogniser. If that takes over 8 s, `_onStartWindowEnded` fires with no text, `_endVisit` stops and shows "empty", then the permission is granted and `start()` goes on to open the mic with a stale session id: it records unseen with the sink events dropped, until the screen cancels. It also breaks the spec ("after the mic opens") and shortens the user's real window on every cold start, the case the removed T-275 retry covered. | Arm `_startTimer`/`_capTimer` only after `start()` returns null (or on the first engine "listening"); on later restarts do not re-arm. Add a test where `start()` is held for over 8 s and the window still gives the user 8 s afterwards. |
| 2 | minor | `_onHeard` (~L222) | `_segment = t` overwrites with an empty final result, so a stray empty `finalResult` after partials would drop words already heard. | Ignore empty text when `_segment` is non-empty. FU-497 |
| 3 | minor | `_onHeard` | A re-sent identical partial resets the pause timer and hint, so an engine that repeats partials can keep a silent session alive up to the 90 s cap. | Reset timers only when the text changed. FU-498 |
| 4 | nit | `_endVisit` | `_cancelTimers()` runs only in `_finish`, after `await stop()`; a late text during `stop()` re-arms the pause timer (harmless, `_finish` cancels it). Cancel timers first for clarity. FU-499 |
| 5 | nit | `voice_controller.dart` imports | `voice_timing.dart` sorted before `voice_models.dart`. FU-500 |

### Checks that passed
- No leaks: `ref.onDispose` cancels all five timers and the port; a restart timer firing after dispose/Done/pause is guarded by `_disposed`, `_userStopped` and the phase.
- No restart loop: `_restartTimer` guard, 200 ms gap, and the loop is bounded by the 8 s window (no text) or the 4 s pause (text) and the 90 s cap. No restart after Done, cap, pause, app pause, cancel or `tryAgain`.
- Late events: `_session` is bumped on every end and every `_finish`, so events from an old run (text, level, ended, error) are dropped. A late `done` after an error-triggered restart is dropped.
- Double parse: Done racing the pause timer runs `_endVisit` twice, but `_finish` flips the phase synchronously, so the parse runs once.
- Join order and duplicates: `_committed` + `_segment` joined by a space; each engine run starts a fresh segment, so a re-sent partial within a run replaces rather than appends. Empty parts skipped.
- Never-restart errors: permission, unavailable (language/network), `other` (incl. busy) go to `_failed` and cancel timers. Only `noSpeech` and `onEnded` restart.
- T-275 removal: no remaining references to `voiceQuickEnd`/`voiceMonotonicProvider`; cold-recogniser early end is now covered by restart, apart from finding 1.
- Privacy: no logging of transcripts (grep over `features/voice` finds no print/log); state-only.
- ARB: `voiceLoggerPausing` in ar (Egyptian) and en with descriptions; generated files updated; no hard-coded strings; hint is a text line (RTL-safe). Lifecycle observer added and removed.
- AC→test map: covered in `voice_timing_test.dart` and `voice_logger_test.dart` (7/9 s, join, 4/5 s pause, 90 s cap, Done, cancel/pause, permission error, ar+en hint). Not covered: finding 1.

### Follow-ups
FU-497 ignore empty text over a non-empty segment; FU-498 reset pause timer only on changed text; FU-499 cancel timers before `stop()` in `_endVisit`; FU-500 import order.

## Lead delta check (T-406 major + FU-497…FU-500)
Fix `16f9ad1d6` (+25/−8 production): the start window and the 90 s cap are armed in `_startEngine(first: true)` only after `port.start()` returns with no error, for the current session while still listening (start window skipped if words were already heard); restarts never re-arm them. `_onHeard` ignores an empty result over a non-empty segment (FU-497) and resets timers only when the text changed (FU-498); `_endVisit` cancels timers before `stop()` (FU-499); import order (FU-500). New test "the 8 s window starts after start() returns" (start held 10 s) fails without the fix (verified by the fix agent) and passes; FU-497/FU-498 tests added. `flutter test -x golden test/features/voice`: 56 passed. **T-406: APPROVED.** FU-497…FU-500 closed in this batch.
