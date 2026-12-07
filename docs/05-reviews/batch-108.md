# Batch 108 review — T-422 (voice stops sooner)

Lead spot-check (C1: tuning constants and their tests).

## T-422 — APPROVED
- `voice_timing.dart`: pause 4 s → 3 s, start window 8 s → 6 s, pause hint 2 s → 1.5 s, engine pause backstop 6 s → 5 s (still above ours); 90 s cap unchanged. No logic change.
- Tests moved to the new values (2.5 s pause keeps listening, 3.5 s ends; 5 s silence listens, 7 s → no speech; start window after `start()` with 6 s); the cap test now talks in 2.25 s steps so the 3 s pause doesn't end it. `flutter test test/features/voice` 64 passed (goldens unchanged), analyze/format clean.
- No follow-ups.
