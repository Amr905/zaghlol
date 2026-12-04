# M10 — Plan ahead: build plan (PLAN-AHEAD)

| | |
|---|---|
| Status | **APPROVED by the PO 2026-12-03 04:39 Cairo** (Phase 4). Build started 2026-12-03 20:01 by the PLAN-AHEAD Lead session on the PO's word |
| Date | 2026-12-03 |
| Inputs | `docs/01-requirements/plan-ahead.md` (D-102…D-109), `docs/02-design/plan-ahead-ux.md` (+ §11), `docs/03-technical/plan-ahead.md` + ADR-028 (approved 2026-12-03 04:31) |
| Tasks | T-380…T-402 (23): C1 1 · C2 8 · C3 8 · C4 4 · docs 2. Opus builders: T-381 (migration), T-399 (restore can overwrite data) |

Ids and batch numbers were free on `main` at `2f43a5d`. **Re-check right before the first batch**: the PO-phone-feedback lane takes new ids from `main` too.

> **Batch naming (2026-12-04):** M10 batches are **M10-1, M10-2, …** — branch `batch/<date>-m10-<n>`, report `docs/05-reviews/batch-m10-<n>.md`. The numbers 106…110 below are the planned order only (106 = M10-1, done; 107 = M10-2, done; 108 = M10-3; 109 = M10-4; 110 = M10-5). The other Lead lane reused 106 on 2026-12-03.

## Lanes
| Lane | Area | Tasks |
|---|---|---|
| Doc | docs and mockups | T-380, T-402 |
| A | app core / data | T-381, T-386, T-388, T-390, T-392, T-394, T-397, T-399, T-401 |
| Q | domain package | T-382, T-383, T-384 |
| P | parsing package + Ask grammar | T-385, T-398 |
| U | UI + ARB | T-387, T-389, T-391, T-393, T-395, T-396, T-400 |

## Batches
| Batch | Tasks (lane) | Why together |
|---|---|---|
| 106 | T-380 (Doc) · T-381 (A, C4, Opus) · T-382 (Q) · T-383 (Q) · T-385 (P) | Roots with no dependencies: docs, schema, pure rules, fee classifier |
| 107 | T-384 (Q) · T-386 (A, C4) · T-388 (A) · T-400 (U, C1) · T-402 (Doc) | Data layers that need only batch 106; mockups and ARB before any screen |
| 108 (M10-3, merged) | T-387 (U) · T-390 (A, C4) · T-392 (A) · T-404 (A, C4) · T-405 (A) | Goal screens, fee storage, streak job; T-404 / T-405 added on 2026-12-04 from the M10-2 review (25 tasks in the milestone). T-389 and T-394 moved to M10-4 |
| 109 (M10-4, merged) | T-389 (U) · T-391 (U) · T-393 (U) · T-394 (A) · T-399 (A, C4) | Forecast screen, fees screens, Home strip and streak card, recap builder, backup/export. T-395 and T-396 moved to M10-5 |
| 110 (M10-5, merged) | T-395 (U) · T-396 (U) · T-397 (A) · T-398 (P) | Recap screen, setup goal question and finish-setup card, notifications / preferences / deep links, Ask intents. T-401 (verification) runs alone as M10-6 |
| 111 (M10-6, merged) | T-401 (A) | Verification: four flows, accessibility pass, benchmarks; two bugs found and fixed (recap notification route, goal history row at 130 % on 360 dp). **M10 complete: 25 of 25.** |
| 109 | T-391 (U) · T-393 (U) · T-395 (U) · T-396 (U) · T-399 (A, C4, Opus) | Remaining screens; backup coverage |
| 110 | T-397 (A) · T-398 (P) · T-401 (A) | Cross-cutting: alerts, Ask, verification |

## Rules for this milestone
- **Order that protects the daily figure:** T-382 changes `safeToSpend`'s signature with callers passing zero; T-386 wires the real amount in one task, with the integration test that Home, budget, Ask and the widget agree.
- **No UI task starts before** T-380 (final keys), T-400 (ARB) and T-402 (mockups) are merged.
- **Schema:** one step only (T-381). Any later table change in this milestone is a new numbered step, never an edit of v9.
- **Privacy:** no task adds a network call. The privacy contract test must pass with an unchanged allow-list (T-401).
- **Switches:** each feature has a local gate constant (ADR-028), all on.

## Critical path
T-381 → T-386 → T-387 / T-393 / T-396 → T-401. Forecast (T-383 → T-388 → T-389) and fees (T-385 → T-390 → T-391) run beside it.

## Not in this plan
The five deferred items (`docs/01-requirements/future-plans.md`). Store-listing or marketing text for the new features.
