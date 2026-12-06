# M11 — Charts plus: build plan (CHARTS-PLUS)

| | |
|---|---|
| Status | **DRAFT, awaiting PO approval** (Phase 4 for CHARTS-PLUS) |
| Date | 2026-12-06 |
| Inputs | `docs/01-requirements/charts-plus.md` (D-110…D-114, PO answers OQ-22…27), `docs/02-design/charts-plus-ux.md` (PO answers 1–6), `docs/03-technical/charts-plus.md` (approved 2026-12-06 02:39, §9 changes accepted) |
| Tasks | T-407…T-421 (15): C1 1 · C2 3 · C3 8 · C4 1 · Docs 2. No Opus builder (no crypto/keys, nothing deletes or overwrites user data). One C4 (T-417), so M11-3 gets the Opus batch reviewer |
| Change size | No schema change (stays v9), no migration, no backend change, nothing new leaves the phone |

Ids were free on `main` (T-406 highest). **Re-check right before the first batch**: the PO-phone-feedback lane takes new ids from `main` too.

**Batch naming:** M11-1, M11-2, … — branch `batch/<date>-m11-<n>`, report `docs/05-reviews/batch-m11-<n>.md`.

## Lanes
| Lane | Area | Tasks |
|---|---|---|
| Doc | docs and mockups | T-411, T-419 |
| A | app core / data / Ask engine | T-409, T-412, T-413, T-414, T-415, T-417, T-421 |
| Q | domain package | T-407 |
| P | parsing package + Ask grammar | T-408 |
| U | UI + ARB | T-410, T-416, T-418, T-420 |

## Batches
| Batch | Tasks (lane, class) | What it delivers | Why together |
|---|---|---|---|
| **M11-1** | T-407 (Q, C3) · T-408 (P, C3) · T-409 (A, C3) · T-410 (U, C1) · T-411 (Doc) | Pure compare and pace/top-day maths; the three typed questions resolve to their own intents (answered locally with "can't answer that yet" until M11-2); chart repository methods for places-in-a-category, the in-category value rule (drill header = donut slice), no-place sum, currencies with activity; `ChartsPlusGate` (false); all 55 strings; redrawn mockups | Roots with no dependencies. Disjoint files: T-407 owns `chart_rules.dart`, `ask_period.dart` and the domain barrel; T-408 owns the parsing package and the app's exhaustive `AskIntent` switches; T-409 owns `chart_repository.dart` |
| **M11-2** | T-412 (A, C3) · T-413 (A, C3) · T-414 (A, C3) · T-415 (A, C3) · T-416 (U, C2) | Chart drills list exactly the counted rows; compare read model and remembered choice; S-29 read model with the single budget-left source; Ask answers for `paceDrivers`, `monthEndLeft`, `topSpendDay` and `askResolved`; better empty state (shape + progress, behind the gate) and the two inflation fixes | Read models need M11-1's maths and queries; the empty state needs the strings and mockups. Four A-lane tasks, but disjoint files (drill/DAO · compare files · category-page files + budget providers · Ask engine). T-416 is the only M11-2 task that edits `chart_detail.dart`, `chart_repository.dart` and `chart_rules.dart` |
| **M11-3** | T-417 (A, **C4**) · T-418 (U, C2) · T-419 (Doc) | Ask from a chart: local-only bound chips, Ask pushed over S-21, chip row C-44 and the three privacy proofs; S-29 page and its entry points, the shared C-43 note widget; SRS / copy deck / design pointers | T-417 is the only M11-3 task that edits `chart_detail.dart`; T-418 is told not to touch it |
| **M11-4** | T-420 (U, C3), then T-421 (A, C2) | Compare on S-21 (C-42 + C-43 line + control). Then verification: flows on the real encrypted DB, accessibility pass, benchmarks and budget rows, **gate turned on** | T-420 needs `openCategoryPage` (T-418) and the chip row placement (T-417) and owns `chart_detail.dart` in this batch. **T-421 is built last on the assembled `batch/…-m11-4` branch after T-420 is merged into it**; one review round covers both |

Every batch holds at most 5 tasks; within a batch no two tasks edit the same file. Generated l10n and the ARB files are touched only by T-410: no other task adds a string. A task that finds it needs a new string stops and reports it (the Lead adds it in a follow-up C1 change, not inside a UI task).

## Dependency chain
```
M11-1                        M11-2                     M11-3                    M11-4
T-407 domain ──┬──────────► T-413 compare RM ───────────────────────────────► T-420 compare UI ─► T-421 verify + gate on
               ├──────────► T-414 S-29 RM ─────────► T-418 S-29 UI ─────────► T-420
               └──┐
T-408 grammar ────┴───────► T-415 Ask engine ──────► T-417 chips (C4) ──────► T-420 (S-21 order), T-421
T-409 repository ─┬───────► T-413, T-414
                  └───────► T-416 empty state ─────────────────────────────────────────────────► T-421
                            T-412 drill chartScope ─► T-418
T-410 ARB ────────────────► T-415, T-416 ──────────► T-417, T-418 ──────────► T-420
T-411 mockups ────────────► T-416 ─────────────────► T-417, T-418 ──────────► T-420
T-410 ─────────────────────────────────────────────► T-419 docs
```

**Critical path:** T-407 → T-415 → T-417 → T-420 → T-421 (the S-29 path T-409 → T-414 → T-418 → T-420 is the same length).

## Rules for this milestone
- **Gate (ADR-028, tech spec §6):** `ChartsPlusGate.enabled` is created `false` by T-409 and **stays `false` on `main` until T-421 turns it on** after its flows and goldens pass. Every UI task builds both branches: gate off = today's app (existing goldens must not change); gate on = the new UI, tested through `chartsPlusEnabledProvider` overrides. Not gated (tech spec §6): the grammar and the three intents, the read-model fixes (in-category value, drill `chartScope`, inflation `have`), and `chartsOpenToFree` stays the outer gate.
- **Order that protects the figures:** T-409 changes the drill header value inside a category (cash cover added back) and T-412 changes which rows a chart drill lists; both are tested against the donut slice so header = slice = places = rows.
- **Privacy:** no task adds a network call. Only `AskTextRequest` can reach the online helper (T-417, three proofs). T-421 runs the privacy contract test with an unchanged allow-list.
- **Money:** integer minor units; means and savings via `roundDiv(…, halfAwayFromZero)`; % via `changeBp` (BigInt). No `double` for money anywhere, not even as an input to bar heights (scale in the painter only).
- **Logs:** no amounts, names, merchants, category ids or question text in `diag_log` or errors; new binding/request/answer types redact `toString`.
- **No UI task starts before** T-410 (ARB) and T-411 (mockups) are merged.
- **Goldens:** regenerate only in the task that causes the change (tech spec §8 list), ar/en × light/True Black, 100/130 %. With the gate off, existing goldens stay byte-identical until T-421.

## Departures from the architect's split (tech spec §10) and why
| Change | Why |
|---|---|
| **Four batches, not three** (M11-4 = compare UI, then verification) | The suggested three batches put dependent tasks in the same batch (task 8 needs 7's `askResolved` in the same wave; 12 needs 8; 14 needs all of batch 3; 4 needs 3's `merchantTotals(categoryId:)`). Builders work from `main` in parallel, so a task can't build on an unmerged sibling. Three of the UI tasks also edit `chart_detail.dart` (thin state, chip row, compare block), so they must sit in three different batches. The compare UI also needs `openCategoryPage` from the S-29 UI. If the Lead prefers three batches, T-420 can be built as a tail task on the M11-3 branch after T-417/T-418 merge, followed by T-421; the review round then covers 5 tasks |
| **Domain split by need, not by file** (T-407 = compare rules + pace/top-day rules + `cycleNamed`; `category_page_rules.dart` moves to T-414) | `categoryTip` and `paceState` both call `changeBp` / `meanMinor`, which live in `compare_rules.dart`, so the suggested tasks 1 and 2 could not run in parallel. The Ask rules are on the critical path and must land in M11-1; the tip is needed only by the S-29 read model |
| **One repository task (T-409) owns every `chart_repository.dart` change in M11-1** and also extracts the counted-spend SQL fragments into a shared file | Suggested tasks 3 and 4 both edited `chart_repository.dart` in the same batch. Extracting the fragments lets T-412 reuse "the same fragments" (tech spec §3.7) without editing the repository |
| **Grammar task (T-408) also fills the app's exhaustive `AskIntent` switches** with a local "can't answer that yet" answer | Appending enum values in the parsing package breaks the app build otherwise. The interim answer is local (never `AskFallbackAnswer`) and lasts one batch |
| **`ChartAskBinding`, `askResolved` and the `_dispatch` split go to the Ask engine task (T-415)**; the C4 task (T-417) keeps the sealed `AskRequest`, `sendBound`, the chip data and the screen plumbing, **plus the chip row on S-21** | The S-21 widget proof (tech spec §4.4 test 2) needs the chip row on S-21, so the row belongs with the C4 task; T-417 keeps all three proofs. This also keeps the C4 task's privacy review in one place |
| **ARB (T-410) is built from UX §7 directly in M11-1; the copy-deck rows follow in T-419 (M11-3)** | Unlike PLAN-AHEAD (T-380 → T-400), the approved UX doc already holds final keys and both languages for all 55 strings. Waiting for a docs task would push the Ask answers (T-415) and every UI task one batch later. T-419 checks Part 6 against the merged ARB |
| **Inflation `have` fix moves from the S-29 read model to the empty-state task (T-416)** | It is the number the progress bar shows and has nothing to do with S-29; it also keeps `chart_rules.dart` / `chart_repository.dart` single-owner in M11-2 |
| **Currency union (EC-90) is behind the gate** | Tech spec §6 lists what is ungated; the union is not on that list and only exists so ghost bars can show. Off, S-20 keeps today's currency list |

## Follow-ups folded in
| FU | Item | Where |
|---|---|---|
| FU-522 | Forecast everyday-figure exclusion in `chart_repository.dart` uses "any goal entry" instead of the live rule | T-409 (owns `chart_repository.dart` in M11-1) |
| FU-529 m-1 | Ask goal chip has no width cap | T-417 (edits `ask_screen.dart` for the back button) |
| FU-529 m-2 | «اقل يوم صرفت فيه» parses as tightest day | T-408 (same cue tables; must resolve to neither `tightestDay` nor `topSpendDay`) |
| FU-529 m-3 | A goal named like a category takes over "left for travel" | T-408, with a stated rule (goal word present → `goalLeft`, else the category reading). **Lead assumption**, recorded in T-408's design note; the reviewer confirms |
| FU-494 (renderer part) | The shared mockup renderer needs `playwright-core` | T-411 documents it next to the renderer |
| FU-530 | Goal names into `MaskSources` (Low privacy). **Approved by the PO 2026-12-06 03:27** | In T-417's required scope, with its own acceptance criterion |

Not folded: the rest of FU-529 ("Open fees radar" / "Open days ahead" buttons, the not-counted line's ARB key) — different files and would need new strings.

## Not in this plan
OOS-25…OOS-30 (pin to Home, share, custom compare period, budget history, subcategory roll-up, chips outside S-21). Deleting the old Categories tab strip / trend card and the keys listed as "no longer used" in UX §7.3: a follow-up after the gate flip (T-421 files it).


## PO answers (2026-12-06 03:27 Cairo) — task board approved

- Board T-407…T-421 in four batches M11-1…M11-4: approved.
- FU-529 m-3 rule (T-408) confirmed: a word that matches both a goal and a category reads as the goal when the question has a goal word, otherwise as the category.
- FU-530 (goal names masked in Ask) is added to T-417.
