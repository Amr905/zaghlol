# ADR-028: PLAN-AHEAD features use local switches, not remote flags

| | |
|---|---|
| Status | Accepted (PO, 2026-12-03 04:31 Cairo) |
| Date | 2026-12-03 |
| Deciders | Product owner (PLAN-AHEAD, D-102…D-109), solution-architect |
| References | `docs/03-technical/plan-ahead.md`; `docs/01-requirements/plan-ahead.md` A-71; `app/lib/core/flags/feature_flags.dart`; `GoldGate.chartsOpenToFree` |

## Context
A-71 said each PLAN-AHEAD feature sits behind its own remote feature flag, on at launch, so it could be held back. The app's remote flags **fail closed**: a flag is ON only when a verified, fresh snapshot from the backend says so. Never synced, stale or unverifiable all read OFF. That is right for Zakah, Smart ROI and the LLM features, which need the server or a sign-off. Savings goals, the forecast, the fees radar, the streak, the recap and the setup card need no server at all.

## Options
1. **Remote flags as A-71.** A new user who is offline on first run, or any user whose snapshot goes stale, loses goals and sees a different safe-to-spend figure (set-aside amounts appear and disappear with connectivity). Rejected.
2. **Remote flags that fail open** (a second flag family, default ON). Adds a second meaning to "flag", and a server outage or a bad snapshot could still flip a user's daily figure. Rejected.
3. **Local switches**: one constant per feature in `app/lib/features/<feature>/domain/gate.dart`, in the style of `GoldGate.chartsOpenToFree`, all `true`. Turning one off takes an app release. **Chosen.**

## Decision
Option 3. No entry is added to `FeatureFlag` or to the backend's flag set. A feature switched off hides its entry points and screens and keeps its data; `setAside` then reads zero so Home never shows a figure the user cannot explain.

## Consequences
- These features behave the same online and offline, which is the product's promise.
- There is no remote kill switch. The risk is accepted because the features only read and write local data and move no money; a faulty release is fixed by an update.
- A-71 is replaced by this ADR (PO confirmed 2026-12-03).
