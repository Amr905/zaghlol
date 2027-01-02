# Task Board — Zaghlol implementation plan

| | |
|---|---|
| Version | 1.1 — revision of the approved v1.0 (2026-11-03) for the merged FU-api-decisions design; **APPROVED 2026-11-06** |
| Phase | 4 — Task breakdown (revision during Phase 5) |
| Inputs | SRS v1.7 (D-45…D-65), Phase 2 design (approved), Phase 3 technical spec with FU-api-decisions merged at `be7dcd1` (ADR-012, backend-api, backend-schema, platform-channels, security-model), final security review `docs/05-reviews/FU-api-decisions.md` (APPROVED) |
| Date | 2026-11-06 |


**186 tasks · 48 user stories · 21 epics · 8 milestones.** Complexity: Low 3 · Medium 73 · High 50 · High-critical 57 · external/human 3. Models: Haiku 3 · Opus 62 · Sonnet 118 · — (human) 3.

**v1.1 changes (2026-11-06):** 9 new M5 tasks (T-178…T-186); T-132 and T-136 split; T-145 lost its binding library to T-183; classes changed: T-137 C2→C3, T-138 C2→C3, T-140 C3→C4. Every changed task file ends with a "Plan revision v1.1" section that says what changed and why. `plan_data.py` / `gen.py` are frozen at v1.0: **do not regenerate** (it would drop v1.1 and the Lead's review follow-ups).

**M9 addition (2026-11-26, approved by the PO in advance (2026-11-26 03:25 Cairo: start the first batch without waiting)):** 44 tasks T-322…T-365 for ASK-LLM and LLM-CATEGORISE (C1 3 · C2 12 · C3 9 · C4 17 · docs/ops 3; Opus 5), batches 90–98; see `m9-llm-plan.md`.

**Open PO decisions carried in task files:** R5-3 (iOS sign-in attestation; criteria written for option (b), with "if (a)" notes in T-131, T-135, T-147, T-145, T-178, T-181, T-183); R6-1 (server-side rule in T-186 by default, disjoint roles alternative in T-137).


Status legend: TODO · IN_PROGRESS · IN_REVIEW · CHANGES_REQUESTED · DONE · BLOCKED


## How to read a task
Every task file has: ID, description, technical details, dependencies, affected components, complexity (Low/Medium/High), recommended model and agent, acceptance criteria, testing requirements, parallelization. Complexity maps to the routing classes in `docs/workflow/model-routing.md`: Low = C1, Medium = C2, High = C3, High (critical) = C4 (automatic for crypto, keys, permissions & native receivers, schema migrations, billing/entitlements, sign-in tokens, Zakah, money primitives, the backend data boundary).


## Milestones
| Milestone | Goal | Tasks |
|---|---|---|
| **M0 — Foundations & spikes** | Repo, CI, encrypted DB, money/l10n/theme/routing core, backend skeleton, risk spikes. | 28 |
| **M1 — Android capture → Home (vertical slice)** | A bank SMS on Android becomes a categorized transaction on the Home screen, offline, encrypted. | 29 |
| **M2 — iOS capture, transactions & categorization** | Shortcuts/Apple Pay/share capture on iOS; full transactions, review queue, accounts & cards, all institution templates. | 29 |
| **M3 — Money brain** | Transfers, refunds, splits, reimbursements, budgets & payday cycle, recurring, notifications, mascot. | 18 |
| **M4 — Insights, chat, voice & wealth** | 12 charts + explanations, Ask Zaghlol, voice logging, wealth & net worth, multi-currency ≈ view, share cards, widgets. | 17 |
| **M5 — Backend services & Zaghlol Gold** | Install/sync/catalog/flags/prices, purchases & entitlements with one-phone Gold (seat service, attestation, same-iPhone seat keys, trusted time), store notifications, optional sign-in, support path, operator CLI. | 35 |
| **M6 — Backup, import/export, OCR, settings & security** | Encrypted Drive/iCloud backup & restore, CSV/XLSX/PDF/online statements, OCR, settings, app lock, delete everything. | 19 |
| **M7 — Flagged features, hardening & launch** | Zakah & ROI behind flags, privacy/perf/a11y/security verification, store release pipelines. | 11 |
| **M8 — Post-audit improvements** | PO requests of 2026-11-19 (hide amounts, charts, app size, dark-mode quip, salary, recurring bills, card types, bank badges, net-worth breakdown) and the open QA / security bugs; self-hosted key custody. | 15 |
| **M9 — LLM helper** | Ask Zaghlol online helper (ASK-LLM, D-88…D-93) and automatic category for unknown merchants (LLM-CATEGORISE, D-94…D-96) on one backend LLM gateway (ADR-027), behind flags that stay off until the launch checklist (T-365). Plan: `m9-llm-plan.md`. **Awaiting PO approval (Phase 4).** | 44 |
| **M10 — Plan ahead** | Savings goals, cash-flow forecast, fees radar, Home streak + next-due strip, monthly recap, finish-setup card + goal question (PLAN-AHEAD, D-102…D-109). On the phone only; schema v9; no backend change. | 23 |
| **M11 — Charts plus** | Compare on a chart, category page S-29, ask from a chart (3 new local intents), better empty state (CHARTS-PLUS, D-110…D-114). On the phone only; no schema or backend change; behind `ChartsPlusGate` until T-421. Plan: `m11-charts-plus-plan.md`. **Awaiting PO approval (Phase 4).** | 15 |

## M0 — Foundations & spikes

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-001](tasks/T-001.md) | Create mono-repo scaffold with pub workspace, app flavors and pure-Dart packages | US-01-1 | Medium | Sonnet | flutter-core-engineer | — | A | 1 | DONE |
| [T-002](tasks/T-002.md) | Add custom lint rules (no double in money, no UI string literals, no print) | US-01-1 | Medium | Sonnet | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-003](tasks/T-003.md) | App CI pipeline (format, analyze, unit, golden, native unit) | US-01-1 | Medium | Sonnet | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-004](tasks/T-004.md) | Pigeon setup and stale-generation check | US-01-1 | Medium | Sonnet | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-005](tasks/T-005.md) | Backend solution scaffold, Docker Compose and CI | US-01-1 | Medium | Sonnet | backend-engineer | — | B | 1 | DONE |
| [T-006](tasks/T-006.md) | OpenAPI v1 spec and contract-test harness | US-13-1 | Medium | Sonnet | backend-engineer | T-005 | B | 2 | DONE |
| [T-007](tasks/T-007.md) | SPK-05: encrypted SQLite (SQLite3MultipleCiphers) + FTS5 trigram on both platforms | US-01-2 | High* | Opus | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-008](tasks/T-008.md) | SPK-01: Android receiver → spool → WorkManager → headless engine latency | US-01-2 | High* | Opus | native-platform-engineer | T-001, T-004 | D | 3 | IN_REVIEW |
| [T-009](tasks/T-009.md) | SPK-03: can an iOS App Intent process immediately with a headless Flutter engine? | US-01-2 | High* | Opus | native-platform-engineer | T-001, T-004 | E | 3 | DONE |
| [T-010](tasks/T-010.md) | SPK-02: OCR accuracy on synthetic InstaPay/wallet receipts | US-01-2 | High | Sonnet | native-platform-engineer | T-001 | D | 2 | MERGED (device run pending) |
| [T-011](tasks/T-011.md) | SPK-04: on-device ar-EG speech availability across the device matrix | US-01-2 | Medium | Sonnet | native-platform-engineer | T-001 | D | 2 | TODO |
| [T-012](tasks/T-012.md) | Money and Currency value types with ISO 4217 table | US-02-2 | High* | Opus | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-013](tasks/T-013.md) | Text & amount normalization utilities (digits, separators, groupings) | US-05-1 | High | Sonnet | parsing-engine-engineer | T-012 | F | 3 | DONE |
| [T-014](tasks/T-014.md) | Result/Failure types, SafeException and domain event bus | US-02-1 | Medium | Sonnet | flutter-core-engineer | T-001 | A | 2 | DONE |
| [T-015](tasks/T-015.md) | Secure key bootstrap for the database key | US-02-1 | High* | Opus | flutter-core-engineer | T-007 | A | 3 | DONE |
| [T-016](tasks/T-016.md) | AppDatabase v1 skeleton: encrypted open, isolate, migration harness | US-02-1 | High* | Opus | flutter-core-engineer | T-015 | A | 4 | DONE |
| [T-017](tasks/T-017.md) | Schema batch A: accounts, balances, raw messages, transactions (+FTS), transfers, offsets, splits | US-06-1 | High* | Opus | flutter-core-engineer | T-016 | A | 5 | DONE |
| [T-018](tasks/T-018.md) | Schema batch B: categories, catalog, rules, budgets, alerts, summaries, recurring | US-07-1 | High* | Opus | flutter-core-engineer | T-016 | A | 5 | DONE |
| [T-019](tasks/T-019.md) | Schema batch C: wealth, prices, Zakah, capture controls, review, settings, outbox, misc | US-02-1 | High* | Opus | flutter-core-engineer | T-016 | A | 5 | DONE |
| [T-020](tasks/T-020.md) | Settings repository with typed accessors and defaults | US-18-1 | Medium | Sonnet | flutter-core-engineer | T-019 | A | 6 | DONE |
| [T-021](tasks/T-021.md) | Redacting local diagnostic log | US-21-1 | High | Sonnet | flutter-core-engineer | T-019, T-014 | A | 6 | DONE |
| [T-022](tasks/T-022.md) | Design tokens, Mint Fresh/Jade Night themes and base components | US-02-3 | Medium | Sonnet | flutter-ui-engineer | T-001 | G | 2 | DONE |
| [T-023](tasks/T-023.md) | Localization scaffold, digits mode and money/date formatting | US-02-2 | Medium | Sonnet | flutter-core-engineer | T-012, T-020 | A | 7 | DONE |
| [T-024](tasks/T-024.md) | App shell: routing, platform tab bars, Add button, deep links | US-02-3 | Medium | Sonnet | flutter-ui-engineer | T-022, T-023 | G | 8 | DONE |
| [T-025](tasks/T-025.md) | Feature flags service (default OFF) | US-13-1 | Medium | Sonnet | flutter-core-engineer | T-019 | A | 6 | DONE |
| [T-026](tasks/T-026.md) | Copy deck part 1: onboarding, capture, Home, transactions, review, accounts | US-20-1 | High | Opus | ux-designer | — | C | 1 | DONE |
| [T-027](tasks/T-027.md) | Copy deck part 2: insights, budget, bills, money, chat, voice, roast, explanations | US-20-1 | High | Opus | ux-designer | — | C | 1 | DONE |
| [T-028](tasks/T-028.md) | Copy deck part 3: settings, Gold, backup, import/export, notifications, errors, legal | US-20-1 | High | Opus | ux-designer | — | C | 1 | DONE |

## M1 — Android capture → Home (vertical slice)

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-029](tasks/T-029.md) | Generate ARB files from copy deck (part 1) | US-02-2 | Low | Haiku | boilerplate-engineer | T-023, T-026 | C | 8 | DONE |
| [T-030](tasks/T-030.md) | Catalog seed pipeline and 14 system categories | US-07-1 | Medium | Sonnet | flutter-core-engineer | T-018 | A | 6 | DONE |
| [T-031](tasks/T-031.md) | Convert real SMS/notification/statement samples into synthetic fixtures (OQ-04/18) | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-013 | F | 4 | BLOCKED |
| [T-032](tasks/T-032.md) | Template registry format, loader and registry_lint CLI | US-05-1 | High | Sonnet | parsing-engine-engineer | T-013 | F | 4 | DONE |
| [T-033](tasks/T-033.md) | Parsing pipeline stages 1–7 and ParseResult | US-05-1 | High | Sonnet | parsing-engine-engineer | T-032, T-012 | F | 5 | DONE |
| [T-034](tasks/T-034.md) | Merchant cleaning and normalized merchant key | US-07-1 | Medium | Sonnet | parsing-engine-engineer | T-013 | F | 4 | DONE |
| [T-035](tasks/T-035.md) | Capture Guard rules in Dart, shared golden cases and config generator | US-03-1 | High* | Opus | parsing-engine-engineer | T-032 | F | 5 | DONE |
| [T-036](tasks/T-036.md) | Templates + fixtures: NBE, CIB, Banque Misr, QNB | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-037](tasks/T-037.md) | Templates + fixtures: InstaPay scenarios and mobile wallets | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-038](tasks/T-038.md) | Android Capture Guard (Kotlin) with config reader | US-03-1 | High* | Opus | native-platform-engineer | T-035, T-008 | D | 6 | DONE |
| [T-039](tasks/T-039.md) | Android encrypted spool + spool host API | US-03-1 | High* | Opus | native-platform-engineer | T-004, T-008 | D | 4 | DONE |
| [T-040](tasks/T-040.md) | SMS receiver (multipart, Guard, spool, enqueue) in prodSms flavor | US-03-1 | High* | Opus | native-platform-engineer | T-038, T-039 | D | 7 | DONE |
| [T-041](tasks/T-041.md) | IngestionWorker with headless Flutter engine and foreground events | US-03-1 | High* | Opus | native-platform-engineer | T-039, T-008 | D | 5 | DONE |
| [T-042](tasks/T-042.md) | Inbox reader for historical scan (sender-filtered, paged) | US-03-2 | High* | Opus | native-platform-engineer | T-004, T-038 | D | 7 | DONE |
| [T-043](tasks/T-043.md) | Bank notification listener service | US-03-3 | High* | Opus | native-platform-engineer | T-038, T-039 | D | 7 | DONE |
| [T-044](tasks/T-044.md) | Android capabilities and permission flows host API | US-03-4 | High* | Opus | native-platform-engineer | T-040, T-043 | D | 8 | DONE |
| [T-045](tasks/T-045.md) | Accounts repository: auto-create, default cash, per-currency balances | US-06-1 | High | Sonnet | flutter-core-engineer | T-017 | A | 6 | DONE |
| [T-046](tasks/T-046.md) | IngestRawMessages use case (dedupe, merge, persist, ack, events) | US-06-1 | High* | Opus | flutter-core-engineer | T-033, T-045, T-014, T-035 | A | 7 | DONE |
| [T-047](tasks/T-047.md) | Capture module (app side): guard config writer, spool orchestrator, degraded mode | US-03-1 | High | Sonnet | flutter-core-engineer | T-046, T-039, T-035 | A | 8 | DONE |
| [T-048](tasks/T-048.md) | Historical inbox scan with progress (Android) | US-03-2 | High | Sonnet | flutter-core-engineer | T-047, T-042 | A | 9 | DONE |
| [T-049](tasks/T-049.md) | Review queue domain and repository | US-06-2 | Medium | Sonnet | flutter-core-engineer | T-019, T-046 | A | 8 | DONE |
| [T-050](tasks/T-050.md) | Transactions repository: query, search, CRUD, soft delete | US-06-3 | Medium | Sonnet | flutter-core-engineer | T-017 | A | 6 | DONE |
| [T-051](tasks/T-051.md) | Payday cycle engine, safe-to-spend, burn line and cycle summaries | US-09-1 | High | Sonnet | flutter-core-engineer | T-012, T-018, T-050 | A | 7 | DONE |
| [T-052](tasks/T-052.md) | Home read model and persistent card filter | US-10-2 | Medium | Sonnet | flutter-core-engineer | T-051, T-050, T-045, T-049 | A | 9 | DONE |
| [T-053](tasks/T-053.md) | ZaghlolAvatar widget with static fallback and reduce-motion | US-10-3 | Medium | Sonnet | flutter-ui-engineer | T-022 | G | 3 | DONE |
| [T-054](tasks/T-054.md) | Home screen S-10 (iOS and Android variants) | US-10-2 | Medium | Sonnet | flutter-ui-engineer | T-052, T-024, T-029, T-053 | G | 10 | DONE |
| [T-055](tasks/T-055.md) | Welcome screen S-01 with language toggle and restore entry | US-10-1 | Medium | Sonnet | flutter-ui-engineer | T-024, T-029, T-053 | G | 9 | DONE |
| [T-056](tasks/T-056.md) | Android capture setup S-02 with live scan and degraded variant | US-10-1 | Medium | Sonnet | flutter-ui-engineer | T-055, T-044, T-048 | G | 10 | DONE |
| [T-057](tasks/T-057.md) | Scan results screen S-06 «دي كروتك؟» | US-10-1 | Medium | Sonnet | flutter-ui-engineer | T-056, T-045 | G | 11 | DONE |

## M2 — iOS capture, transactions & categorization

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-058](tasks/T-058.md) | Native Egyptian-speaker review of the copy deck | US-20-1 | Medium | — (human) | external | T-026, T-027, T-028 | C | 2 | TODO |
| [T-059](tasks/T-059.md) | Compile the 600+ Egyptian merchant seed list (OQ-05) | US-20-1 | Medium | — (human) | external | T-030 | C | 7 | IN_REVIEW (built, batch 39) |
| [T-060](tasks/T-060.md) | Android share/paste intake (text, image, PDF, CSV) | US-03-4 | High* | Opus | native-platform-engineer | T-004 | D | 3 | DONE |
| [T-061](tasks/T-061.md) | iOS Capture Guard (Swift) with config reader | US-04-1 | High* | Opus | native-platform-engineer | T-035, T-009 | E | 6 | DONE |
| [T-062](tasks/T-062.md) | iOS encrypted spool, host API and background refresh | US-04-1 | High* | Opus | native-platform-engineer | T-004, T-009 | E | 4 | DONE |
| [T-063](tasks/T-063.md) | App Intents for Message and Wallet automations | US-04-1 | High* | Opus | native-platform-engineer | T-061, T-062 | E | 7 | DONE |
| [T-064](tasks/T-064.md) | Shortcut package, iCloud link and setup checker | US-04-1 | High | Sonnet | native-platform-engineer | T-063 | E | 8 | DONE |
| [T-065](tasks/T-065.md) | iOS Share Extension (text, image, PDF) | US-04-2 | High* | Opus | native-platform-engineer | T-062 | E | 5 | DONE |
| [T-066](tasks/T-066.md) | Capture module iOS integration (drain, BG refresh, checker state) | US-04-1 | High | Sonnet | flutter-core-engineer | T-047, T-062, T-064 | A | 9 | DONE |
| [T-067](tasks/T-067.md) | iOS capture setup S-03 (add Shortcut, check setup, first expense) | US-10-1 | Medium | Sonnet | flutter-ui-engineer | T-055, T-066 | G | 10 | DONE |
| [T-068](tasks/T-068.md) | Templates + fixtures: Egyptian banks batch 1 | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-069](tasks/T-069.md) | Templates + fixtures: Egyptian banks batch 2 | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-070](tasks/T-070.md) | Templates + fixtures: BNPL (valU, Sympl, Souhoola, Shahry, Aman, Forsa, Contact) | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-071](tasks/T-071.md) | Templates + fixtures: Wise, Revolut, Monzo, bunq, N26, Payoneer | US-05-1 | High | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-072](tasks/T-072.md) | Templates + fixtures: HDFC, Paytm, Al Rajhi, Emirates NBD/Liv, GCC (S rows) | US-05-1 | Medium | Sonnet | parsing-engine-engineer | T-033 | F | 6 | DONE |
| [T-073](tasks/T-073.md) | Generic parser for unknown financial senders | US-05-2 | High | Sonnet | parsing-engine-engineer | T-033, T-034 | F | 6 | DONE |
| [T-074](tasks/T-074.md) | Merchant rules repository and apply-to-past | US-07-1 | Medium | Sonnet | flutter-core-engineer | T-018, T-050 | A | 7 | DONE |
| [T-075](tasks/T-075.md) | Categorizer with fuzzy merchant matching | US-07-1 | High | Sonnet | parsing-engine-engineer | T-034, T-018, T-074, T-030 | F | 8 | DONE |
| [T-076](tasks/T-076.md) | Re-parse job after registry version bump | US-06-2 | High | Sonnet | flutter-core-engineer | T-046, T-032 | A | 8 | DONE |
| [T-077](tasks/T-077.md) | Bulk edit and undo use case | US-06-3 | High | Sonnet | flutter-core-engineer | T-050, T-074 | A | 8 | DONE |
| [T-078](tasks/T-078.md) | Ignore rules domain: per card/channel, before-seen, keep/delete, re-scan | US-06-4 | High | Sonnet | flutter-core-engineer | T-047, T-050 | A | 9 | DONE |
| [T-079](tasks/T-079.md) | Transactions list S-11 with filters, search and selection mode | US-06-3 | Medium | Sonnet | flutter-ui-engineer | T-050, T-077, T-024, T-029 | G | 9 | DONE |
| [T-080](tasks/T-080.md) | Transaction detail S-12 and add/edit sheet S-13 | US-06-3 | Medium | Sonnet | flutter-ui-engineer | T-050, T-075, T-045, T-029 | G | 9 | DONE |
| [T-081](tasks/T-081.md) | Review queue S-14 | US-06-2 | Medium | Sonnet | flutter-ui-engineer | T-049, T-074, T-029 | G | 9 | DONE |
| [T-082](tasks/T-082.md) | Quick add sheet S-30 | US-06-3 | Low | Haiku | boilerplate-engineer | T-024, T-029 | G | 9 | DONE |
| [T-083](tasks/T-083.md) | Money tab S-40 (accounts per currency) | US-06-5 | Medium | Sonnet | flutter-ui-engineer | T-045, T-052, T-029 | G | 10 | DONE |
| [T-084](tasks/T-084.md) | Card detail S-41, compare cards S-42 | US-06-5 | Medium | Sonnet | flutter-ui-engineer | T-083, T-051 | G | 11 | DONE |
| [T-085](tasks/T-085.md) | Add/edit card S-43 (type → bank → details), merge and hide | US-06-5 | Medium | Sonnet | flutter-ui-engineer | T-083, T-078 | G | 11 | DONE |
| [T-086](tasks/T-086.md) | Capture settings S-61 and card capture sheet S-62 | US-06-4 | Medium | Sonnet | flutter-ui-engineer | T-078, T-029 | G | 10 | DONE |

## M3 — Money brain

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-087](tasks/T-087.md) | Generate ARB files from copy deck (parts 2–3) | US-02-2 | Low | Haiku | boilerplate-engineer | T-029, T-027, T-028 | C | 9 | DONE |
| [T-088](tasks/T-088.md) | Produce zaghlol.riv from the vector rig (illustrator) | US-10-3 | Medium | — (human) | external | — | C | 1 | TODO |
| [T-089](tasks/T-089.md) | Self-transfer pairing, FX conversions and card settlements | US-08-1 | High | Sonnet | flutter-core-engineer | T-046, T-050 | A | 8 | DONE |
| [T-090](tasks/T-090.md) | Refund matching and offset links | US-08-2 | High | Sonnet | flutter-core-engineer | T-089 | A | 9 | DONE |
| [T-091](tasks/T-091.md) | Splits and reimbursements with allocation and unassign | US-08-2 | High | Sonnet | flutter-core-engineer | T-090 | A | 10 | DONE |
| [T-092](tasks/T-092.md) | Reimbursement and cross-currency pair suggestions | US-08-2 | Medium | Sonnet | flutter-core-engineer | T-091, T-049 | A | 11 | DONE |
| [T-093](tasks/T-093.md) | Split/reimbursement sheet S-15 and link-transfer sheet S-16 | US-08-2 | Medium | Sonnet | flutter-ui-engineer | T-091, T-089, T-080 | G | 11 | DONE |
| [T-094](tasks/T-094.md) | Local notifications service (types, quiet hours, redaction) | US-10-4 | Medium | Sonnet | flutter-core-engineer | T-020 | A | 7 | DONE |
| [T-095](tasks/T-095.md) | Budgets per category and currency with threshold alerts | US-09-1 | Medium | Sonnet | flutter-core-engineer | T-051, T-094 | A | 8 | DONE |
| [T-096](tasks/T-096.md) | Subscriptions detection, installments, gameya, card dues and reminders | US-09-2 | High | Sonnet | flutter-core-engineer | T-050, T-094 | A | 8 | DONE |
| [T-097](tasks/T-097.md) | Contextual setup suggestions (payday, budgets, backup) | US-10-1 | Medium | Sonnet | flutter-core-engineer | T-051, T-049 | A | 9 | DONE |
| [T-098](tasks/T-098.md) | Mascot trigger policy (shocked, detective, proud, tour guide) | US-10-3 | Medium | Sonnet | flutter-core-engineer | T-051, T-089, T-095 | A | 9 | DONE |
| [T-099](tasks/T-099.md) | Wire motion-only mascot moments to UI events | US-10-3 | Medium | Sonnet | flutter-ui-engineer | T-053, T-088 | G | 4 | IN_REVIEW (built, batch 39) |
| [T-100](tasks/T-100.md) | Duplicate-charge and weekly-summary notifications | US-10-4 | Medium | Sonnet | flutter-core-engineer | T-094, T-046, T-051 | A | 8 | DONE |
| [T-101](tasks/T-101.md) | Insights shell and Budget S-22 (+ edit budgets) | US-09-1 | Medium | Sonnet | flutter-ui-engineer | T-095, T-087, T-024 | G | 10 | DONE |
| [T-102](tasks/T-102.md) | Bills & installments S-24 and add/edit recurring item | US-09-2 | Medium | Sonnet | flutter-ui-engineer | T-096, T-087 | G | 10 | DONE |
| [T-103](tasks/T-103.md) | App lock, privacy overlay and screenshot hiding | US-18-2 | High | Sonnet | native-platform-engineer | T-004, T-020 | D | 7 | DONE |
| [T-104](tasks/T-104.md) | Home contextual cards and Settings 'finish setup' | US-10-1 | Medium | Sonnet | flutter-ui-engineer | T-054, T-097, T-103 | G | 11 | DONE |

## M4 — Insights, chat, voice & wealth

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-105](tasks/T-105.md) | Chart query layer for all 12 charts | US-11-1 | High | Sonnet | flutter-core-engineer | T-051, T-096, T-091 | A | 11 | DONE |
| [T-106](tasks/T-106.md) | Explanation template engine (basic vs deep coaching) | US-11-1 | High | Sonnet | flutter-core-engineer | T-105, T-027 | A | 12 | DONE |
| [T-107](tasks/T-107.md) | Charts S-20: four Free charts and Gold-locked previews | US-11-1 | Medium | Sonnet | flutter-ui-engineer | T-105, T-101 | G | 12 | DONE |
| [T-108](tasks/T-108.md) | Chart detail with explanation S-21 | US-11-1 | Medium | Sonnet | flutter-ui-engineer | T-106, T-107 | G | 13 | DONE |
| [T-109](tasks/T-109.md) | Egyptian Arabic voice-phrase parser and 200-phrase fixtures | US-11-3 | High | Sonnet | parsing-engine-engineer | T-013, T-075 | F | 9 | DONE |
| [T-110](tasks/T-110.md) | Ask Zaghlol intent engine (grammar, slots, query plans, answers, roast) | US-11-2 | High | Sonnet | parsing-engine-engineer | T-105, T-027 | F | 12 | DONE |
| [T-111](tasks/T-111.md) | Ask Zaghlol screen S-50 | US-11-2 | Medium | Sonnet | flutter-ui-engineer | T-110 | G | 13 | DONE |
| [T-112](tasks/T-112.md) | Prices and FX store in app (sync-fed, manual override, stale) | US-12-1 | Medium | Sonnet | flutter-core-engineer | T-019 | A | 6 | DONE |
| [T-113](tasks/T-113.md) | Assets, liabilities, net worth per unit and snapshots | US-12-1 | High | Sonnet | flutter-core-engineer | T-112, T-045, T-096 | A | 9 | DONE |
| [T-114](tasks/T-114.md) | Charts: remaining eight (Gold) | US-11-1 | Medium | Sonnet | flutter-ui-engineer | T-107, T-113 | G | 13 | DONE |
| [T-115](tasks/T-115.md) | ≈ combined view service (target currency, rate date, exclusions) | US-12-2 | High | Sonnet | flutter-core-engineer | T-012, T-112 | A | 7 | DONE |
| [T-116](tasks/T-116.md) | Shared per-currency figures and currency switcher component | US-12-2 | Medium | Sonnet | flutter-ui-engineer | T-115, T-054 | G | 11 | DONE |
| [T-117](tasks/T-117.md) | Achievement share cards with hidden amounts by default | US-11-4 | Medium | Sonnet | flutter-ui-engineer | T-105, T-022 | G | 12 | DONE |
| [T-118](tasks/T-118.md) | Home-screen widgets (Android Glance, iOS WidgetKit) | US-11-4 | High | Sonnet | native-platform-engineer | T-051, T-004 | E | 8 | DONE |
| [T-119](tasks/T-119.md) | Gold gate matrix and entitlement state (local) | US-14-1 | Medium | Sonnet | flutter-core-engineer | T-025, T-020 | A | 7 | DONE |
| [T-120](tasks/T-120.md) | Voice logger S-31 with on-device-first recognition and monthly limit | US-11-3 | High | Sonnet | flutter-ui-engineer | T-109, T-119, T-011 | G | 10 | DONE |
| [T-121](tasks/T-121.md) | Money tab assets, Add asset S-44 and Prices S-45 | US-12-1 | Medium | Sonnet | flutter-ui-engineer | T-113, T-083, T-119 | G | 11 | DONE |

## M5 — Backend services & Zaghlol Gold

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-122](tasks/T-122.md) | EF Core model and initial migration for all backend tables + DB roles | US-13-1 | High* | Opus | backend-engineer | T-005 | B | 2 | DONE |
| [T-123](tasks/T-123.md) | Signing service (ES256 via KMS abstraction) and response-signature middleware | US-13-1 | High* | Opus | backend-engineer | T-005 | B | 2 | DONE |
| [T-124](tasks/T-124.md) | Install registration, install-token auth, rate limits, idempotency, strict DTOs | US-13-1 | High* | Opus | backend-engineer | T-122, T-123, T-006 | B | 3 | DONE |
| [T-125](tasks/T-125.md) | Catalog versions, deltas, signed full snapshots and admin draft/publish | US-13-1 | High | Opus | backend-engineer | T-122, T-123 | B | 3 | DONE |
| [T-126](tasks/T-126.md) | Feature flags with targeting rules and admin endpoints | US-13-1 | Medium | Sonnet | backend-engineer | T-122 | B | 3 | DONE |
| [T-127](tasks/T-127.md) | Price service: local Egyptian gold-market adapter, FX adapter, worker, override | US-12-1 | High | Sonnet | backend-engineer | T-122 | B | 3 | DONE |
| [T-128](tasks/T-128.md) | Daily POST /v1/sync with throttle, contributions and bank-request intake | US-13-1 | High* | Opus | backend-engineer | T-124, T-125, T-126, T-127, T-123 | B | 4 | DONE |
| [T-129](tasks/T-129.md) | Contribution aggregation, review list and promote/reject | US-13-2 | Medium | Sonnet | backend-engineer | T-128, T-125 | B | 5 | DONE |
| [T-130](tasks/T-130.md) | Google Play purchase verification, acknowledgement and sweeper | US-14-1 | High* | Opus | backend-engineer | T-124, T-123 | B | 4 | DONE |
| [T-131](tasks/T-131.md) | App Store verification (JWS chain, Server API status, appAccountToken) | US-14-1 | High* | Opus | backend-engineer | T-124, T-123 | B | 4 | DONE |
| [T-132](tasks/T-132.md) | Entitlement tokens, GET /v1/entitlement, seat at verify and sync entitlement block | US-14-1 | High* | Opus | backend-engineer | T-128, T-130, T-131, T-184 | B | 5 | DONE |
| [T-133](tasks/T-133.md) | Google RTDN push endpoint, processing worker and voided reconciliation | US-14-1 | High* | Opus | backend-engineer | T-130 | B | 5 | DONE |
| [T-134](tasks/T-134.md) | App Store Server Notifications V2 endpoint and reconciliation | US-14-1 | High* | Opus | backend-engineer | T-131 | B | 5 | DONE |
| [T-135](tasks/T-135.md) | Accounts: Google/Apple ID token sign-in, linking, sign-out, delete, Android Apple callback | US-15-1 | High* | Opus | backend-engineer | T-132, T-182, T-184 | B | 6 | DONE |
| [T-136](tasks/T-136.md) | Operator auth (OIDC + MFA), roles, audit log and support lookup | US-13-2 | High* | Opus | backend-engineer | T-122 | B | 3 | IN_REVIEW |
| [T-137](tasks/T-137.md) | zaghlol-ops CLI for catalog, flags, prices, contributions and support, plus support runbook | US-13-2 | High | Sonnet | backend-engineer | T-136, T-186, T-125, T-126, T-127, T-129 | B | 7 | IN_REVIEW (approved, batch 44) |
| [T-138](tasks/T-138.md) | Backend observability: OpenTelemetry, metrics, dashboards, alert rules | US-21-1 | High | Sonnet | backend-engineer | T-005 | B | 2 | DONE |
| [T-139](tasks/T-139.md) | Retention purger and log privacy settings | US-13-1 | Medium | Sonnet | backend-engineer | T-122, T-138 | B | 3 | DONE |
| [T-140](tasks/T-140.md) | Infrastructure as code and deployment pipeline (staging, prod) | US-13-1 | High* | Opus | backend-engineer | T-138 | B | 3 | BLOCKED |
| [T-141](tasks/T-141.md) | App BackendClient: generated DTOs, ES256 verification, lazy install registration | US-13-1 | High* | Opus | flutter-core-engineer | T-006, T-019 | A | 6 | DONE |
| [T-142](tasks/T-142.md) | Merchant contribution opt-in and outbox with on-device filters | US-07-2 | High* | Opus | flutter-core-engineer | T-075, T-019 | A | 9 | DONE |
| [T-143](tasks/T-143.md) | Daily sync orchestrator: throttle, back-off, atomic apply, re-categorize | US-13-1 | High | Opus | flutter-core-engineer | T-141, T-075, T-142, T-112, T-025, T-144 | A | 10 | DONE |
| [T-144](tasks/T-144.md) | Entitlement token verification, trusted time, offline cache and grace | US-14-1 | High* | Opus | flutter-core-engineer | T-119, T-141, T-180 | A | 8 | DONE |
| [T-145](tasks/T-145.md) | In-app purchase flow, backend verify, background retry and restore | US-14-1 | High* | Opus | flutter-core-engineer | T-144, T-141, T-178, T-179, T-183 | A | 9 | DONE |
| [T-146](tasks/T-146.md) | Paywall S-68, locked previews, upgrade prompt cap and Gold status messages | US-14-1 | Medium | Sonnet | flutter-ui-engineer | T-145, T-144, T-087 | G | 10 | DONE |
| [T-147](tasks/T-147.md) | Optional sign-in, account screen S-69, sign-out and delete account | US-15-1 | High* | Opus | flutter-core-engineer | T-141, T-144, T-145, T-179, T-183 | A | 10 | DONE |
| [T-178](tasks/T-178.md) | AttestationHostApi (Play Integrity standard request, App Attest) and release network security config | US-14-1 | High* | Opus | native-platform-engineer | T-004 | D | 3 | DONE |
| [T-179](tasks/T-179.md) | SeatKeyHostApi (iOS Secure Enclave seat keys) and Dart seat-key service | US-14-1 | High* | Opus | native-platform-engineer | T-004, T-141 | E | 7 | DONE |
| [T-180](tasks/T-180.md) | TrustedClockHostApi (monotonic clock with sleep, boot reference) on both platforms | US-14-1 | High* | Opus | native-platform-engineer | T-004 | D | 3 | DONE |
| [T-181](tasks/T-181.md) | Backend attestation verifiers: Play Integrity decode and App Attest attestation/assertion, with fakes | US-14-1 | High* | Opus | backend-engineer | T-122 | B | 3 | DONE |
| [T-182](tasks/T-182.md) | Backend seat-key proof verifier and keyed hashes (K_seat), with fakes | US-14-1 | High* | Opus | backend-engineer | T-122, T-123 | B | 3 | DONE |
| [T-183](tasks/T-183.md) | Dart request-binding library: JCS, strict JSON parser, restore and seat-key hashes over shared vectors | US-14-1 | High* | Opus | flutter-core-engineer | T-001, T-014 | A | 3 | DONE |
| [T-184](tasks/T-184.md) | Seat service: bind, move, same-iPhone rebind with cap, claimants, reclaim and support-move primitive | US-14-1 | High* | Opus | backend-engineer | T-122, T-182 | B | 4 | DONE |
| [T-185](tasks/T-185.md) | POST /v1/purchases/restore: strict parse, install binding, attestation, seat outcomes and limits | US-14-1 | High* | Opus | backend-engineer | T-132, T-181, T-182, T-184 | B | 6 | DONE |
| [T-186](tasks/T-186.md) | Support seat:move, purchase:detach and purchase:unfreeze endpoints with dispute freeze | US-13-2 | High* | Opus | backend-engineer | T-136, T-184, T-130, T-131, T-132 | B | 6 | DONE |

## M6 — Backup, import/export, OCR, settings & security

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-148](tasks/T-148.md) | Backup file format: Argon2id-wrapped key and chunked AES-256-GCM | US-16-1 | High* | Opus | flutter-core-engineer | T-015 | A | 4 | DONE |
| [T-149](tasks/T-149.md) | Backup snapshot and restore swap with schema checks | US-16-1 | High* | Opus | flutter-core-engineer | T-148, T-017, T-018, T-019, T-020 | A | 7 | DONE |
| [T-150](tasks/T-150.md) | Google Drive appDataFolder backend | US-16-1 | High* | Opus | flutter-core-engineer | T-149 | A | 8 | DONE |
| [T-151](tasks/T-151.md) | iCloud backup host (native) and Dart adapter | US-16-1 | High* | Opus | native-platform-engineer | T-149, T-004 | E | 8 | DONE |
| [T-152](tasks/T-152.md) | Backup schedules, slots and reminders (Free 1 slot, Gold 5 versions) | US-16-1 | High | Sonnet | flutter-core-engineer | T-150, T-151, T-119, T-094 | A | 9 | DONE |
| [T-153](tasks/T-153.md) | Backup & restore screens S-66 and S-04 | US-16-1 | Medium | Sonnet | flutter-ui-engineer | T-152, T-087 | G | 10 | DONE |
| [T-154](tasks/T-154.md) | CSV and Excel export with preview for Free | US-17-1 | Medium | Sonnet | flutter-core-engineer | T-050, T-119 | A | 8 | DONE |
| [T-155](tasks/T-155.md) | Zaghlol CSV import with duplicate detection | US-17-1 | High | Sonnet | flutter-core-engineer | T-046, T-154 | A | 9 | DONE |
| [T-156](tasks/T-156.md) | Bank PDF statement import (CIB, NBE, QNB, Banque Misr) | US-17-1 | High | Sonnet | parsing-engine-engineer | T-033, T-031 | F | 6 | BLOCKED |
| [T-157](tasks/T-157.md) | Online-bank statement import (Wise, Revolut, Monzo, bunq, N26) | US-17-1 | High | Sonnet | parsing-engine-engineer | T-155, T-071 | F | 10 | BLOCKED |
| [T-158](tasks/T-158.md) | Import flow S-67 (source, summary, done) | US-17-1 | Medium | Sonnet | flutter-ui-engineer | T-156, T-157, T-155, T-119 | G | 11 | DONE |
| [T-159](tasks/T-159.md) | Android OCR host (ML Kit Latin + Tesseract Arabic) | US-17-2 | High | Sonnet | native-platform-engineer | T-010, T-004 | D | 3 | IN_REVIEW (built, batch 39) |
| [T-160](tasks/T-160.md) | iOS OCR host (Vision) | US-17-2 | High | Sonnet | native-platform-engineer | T-010, T-004 | E | 3 | DONE |
| [T-161](tasks/T-161.md) | Receipt/screen OCR templates and confirmation screen S-32 | US-17-2 | Medium | Sonnet | parsing-engine-engineer | T-159, T-160, T-033 | F | 6 | DONE |
| [T-162](tasks/T-162.md) | Settings S-60 incl. privacy info and About | US-18-1 | Medium | Sonnet | flutter-ui-engineer | T-020, T-087, T-115 | G | 10 | DONE |
| [T-163](tasks/T-163.md) | Categories & rules S-63/S-64 incl. custom categories (Gold) | US-18-1 | Medium | Sonnet | flutter-ui-engineer | T-074, T-119 | G | 8 | DONE |
| [T-164](tasks/T-164.md) | Custom message template builder engine and screen S-65 (Gold) | US-05-3 | High | Sonnet | parsing-engine-engineer | T-033, T-119 | F | 8 | DONE |
| [T-165](tasks/T-165.md) | Exclude app data from OS backups and device transfer | US-18-2 | High* | Opus | native-platform-engineer | T-001 | D | 2 | TODO |
| [T-166](tasks/T-166.md) | Delete everything (local wipe + backend install delete) | US-18-2 | High* | Opus | flutter-core-engineer | T-015, T-141, T-152, T-145, T-179 | A | 10 | DONE |

## M7 — Flagged features, hardening & launch

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-167](tasks/T-167.md) | Zakah engine (hawl, nisab, native-unit dues) | US-19-1 | High* | Opus | flutter-core-engineer | T-113 | A | 10 | DONE |
| [T-168](tasks/T-168.md) | Zakah screen S-46 behind flag with disclaimer | US-19-1 | Medium | Sonnet | flutter-ui-engineer | T-167, T-025, T-087 | G | 11 | DONE |
| [T-169](tasks/T-169.md) | Smart ROI general-advice rules with no-names check | US-19-2 | High | Sonnet | flutter-core-engineer | T-105 | A | 12 | DONE |
| [T-170](tasks/T-170.md) | Smart ROI screen S-51 behind flag | US-19-2 | Medium | Sonnet | flutter-ui-engineer | T-169, T-025, T-087 | G | 13 | DONE |
| [T-171](tasks/T-171.md) | Privacy verification suite (sandbox scan, data-boundary proxy, ignore no-trace) | US-21-1 | High* | Opus | test-engineer | T-166, T-143, T-078, T-149, T-165 | A | 11 | DONE |
| [T-172](tasks/T-172.md) | Device end-to-end suites (Android killed-app capture, iOS intents, backup, purchases) | US-21-1 | High | Sonnet | test-engineer | T-056, T-067, T-153, T-145, T-147 | A | 11 | TODO |
| [T-173](tasks/T-173.md) | Performance benchmarks and CI budgets | US-21-1 | Medium | Sonnet | test-engineer | T-033, T-050, T-105, T-048 | A | 12 | DONE |
| [T-174](tasks/T-174.md) | Accessibility and golden coverage pass (130% text, both themes, screen readers) | US-21-1 | Medium | Sonnet | test-engineer | T-054, T-079, T-162, T-107 | G | 13 | DONE |
| [T-175](tasks/T-175.md) | Security assessment: MobSF, ZAP, dependency scans, pen test | US-21-1 | High* | Opus | security-privacy-reviewer | T-171, T-140 | A | 12 | IN_PROGRESS (pass 1, batch 44) |
| [T-176](tasks/T-176.md) | Android release pipeline, Play listings, Data safety and SMS declaration package | US-21-1 | High | Sonnet | flutter-core-engineer | T-172, T-171 | A | 12 | TODO |
| [T-177](tasks/T-177.md) | iOS release pipeline, privacy labels and App Review notes | US-21-1 | High | Sonnet | flutter-core-engineer | T-172, T-171 | A | 12 | TODO |

\* = critical (C4): Opus + security-privacy-reviewer.


## M8 — Post-audit improvements

Added 2026-11-19 at the PO's request (SRS v1.9, D-67…D-69). Bottom-bar and dark-mode redesigns are **not** tasks yet: they wait for the PO to pick a design on the design canvas.

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-187](tasks/T-187.md) | Hide amounts in the app (eye toggle, `****`) | PO 11-19 | High | Sonnet | flutter-ui-engineer | — | G | 12 | DONE (merged #77) |
| [T-188](tasks/T-188.md) | Chart period selector (presets, stepping, custom range) | PO 11-19 | High | Sonnet | flutter-core-engineer | — | A | 12 | DONE (merged #77) |
| [T-189](tasks/T-189.md) | Charts review: interaction, comparison and clarity (mockups first) | PO 11-19 | High | Opus→Sonnet | ux-designer → flutter-ui-engineer | T-188 | G | 13 | DONE (batch 56) |
| [T-190](tasks/T-190.md) | App size: measure and reduce (~150 MB reported) | PO 11-19 | High | Sonnet | native-platform-engineer | — | N | 12 | IN_REVIEW (approved, batch 50; release smoke on a device and OCR/PDF decision open) |
| [T-191](tasks/T-191.md) | Production trust anchors in release builds (BUG-001) | QA | High* | Opus | flutter-core-engineer | T-140 | A | 13 | BLOCKED |
| [T-192](tasks/T-192.md) | Security pass-1 leftovers (L-3, L-4, L-5, scan pins) | T-175 | Medium | Sonnet | backend-engineer | — | B | 12 | IN_PROGRESS (L-5, pins, gitleaks narrowing done in batch 50; L-4 and L-3 sign-off wait on the PO) |
| [T-193](tasks/T-193.md) | Follow-up sweep FU-263 / FU-264 | batches 43–44 | Medium | Sonnet | backend-engineer + flutter-core-engineer | batches 43–44 merged | B | 12 | DONE (batch 54; AC5 emulator run docs/05-reviews/T-193-device.md) |
| [T-194](tasks/T-194.md) | Dark-mode quip «يعني تبقى فلوسك والمود؟» | PO 11-19 | Low | Haiku | boilerplate-engineer | — | G | 12 | DONE (merged #77) |
| [T-195](tasks/T-195.md) | Salary as income: add it manually, use the SMS when it arrives | PO 11-19 | High | Sonnet | flutter-core-engineer | — | A | 12 | DONE (merged #77) |
| [T-196](tasks/T-196.md) | Recurring every 1/3/6/12 months becomes a bill automatically | PO 11-19 | High | Sonnet | flutter-core-engineer | — | A | 12 | DONE (merged #77) |
| [T-197](tasks/T-197.md) | Tell credit cards from debit cards at a glance | PO 11-19 | Medium | Sonnet | flutter-ui-engineer | — | G | 12 | DONE (merged #77) |
| [T-198](tasks/T-198.md) | Bank badges: real initials and brand colours (not «بنك»), everywhere | PO 11-19 | Medium | Sonnet | flutter-ui-engineer | — | G | 12 | DONE (merged #77) |
| [T-199](tasks/T-199.md) | Net worth breakdown: where the number comes from, balance per bank | PO 11-19 | High | Sonnet (+Opus note) | flutter-core-engineer | — | A | 12 | DONE (merged #77) |
| [T-200](tasks/T-200.md) | Production key files: hardened file KMS (no cloud) | PO 11-20 | High* | Opus | backend-engineer | — | B | 12 | DONE (merged #77) |
| [T-201](tasks/T-201.md) | Self-hosted OpenBao Transit KMS adapter | PO 11-20 | High* | Opus | backend-engineer | T-200 | B | 13 | DONE (merged #77) |
| [T-202](tasks/T-202.md) | True Black dark theme and bar tokens (rework of T-022; D-79) | PO 11-21 | Medium | Sonnet | flutter-ui-engineer | T-022 | G | 54 | DONE (batch 53) |
| [T-203](tasks/T-203.md) | Shared bottom bar option A (rework of T-024; D-77, D-78) | PO 11-21 | Medium | Sonnet | flutter-ui-engineer | T-202 | G | 54 | DONE (batch 53) |
| [T-204](tasks/T-204.md) | Home one shared look + True Black dark pass on all screens (rework of T-054) | PO 11-21 | Medium | Sonnet | flutter-ui-engineer | T-202, T-203 | G | 54 | DONE (batch 53) |
| [T-205](tasks/T-205.md) | Key provider for Windows shared hosting (HostSecrets, custody opt-in; D-80) | PO 11-21 | High | Opus | backend-engineer | T-200, T-201 | A | 55 | DONE (batch 55; first real deploy pending) |
| [T-206](tasks/T-206.md) | MonsterASP.NET (IIS) hosting profile, embedded workers, Web Deploy workflow, keep-alive | PO 11-21 | Med-High | Sonnet | backend-engineer | T-205 | A | 55 | DONE (batch 55; first real deploy pending) |
| [T-207](tasks/T-207.md) | Aiven for PostgreSQL profile (verify-full TLS, pool budget, avnadmin bootstrap, migrations, backups) | PO 11-21 | Medium | Sonnet | backend-engineer | — | A | 55 | DONE (batch 55; first real deploy pending) |
| [T-208](tasks/T-208.md) | Installed app size on the phone (what the 250 MB is, packaging check, arm64 sideload build) | PO 11-22 | Medium | Sonnet | native-platform-engineer | — | A | 56 | DONE (batch 57) |
| [T-209](tasks/T-209.md) | Charts v2: tabbed Insights shell and Overview tab (pace hero, categories, saved each month, coming up) | PO 11-22 | High | Sonnet | flutter-ui-engineer | T-189 | G | 58 | DONE (batch 58) |
| [T-210](tasks/T-210.md) | Charts v2: Categories tab | PO 11-22 | Medium | Sonnet | flutter-ui-engineer | T-209 | G | 58 | DONE (batch 58) |
| [T-211](tasks/T-211.md) | Charts v2: Trends tab (in and out, saved each month, day-by-day heatmap) | PO 11-22 | Medium | Sonnet | flutter-ui-engineer | T-209 | G | 58 | DONE (batch 58) |
| [T-212](tasks/T-212.md) | Build zaghlol.riv in code (no Rive editor) | PO 11-23 | High | Sonnet | flutter-ui-engineer | — | G | 59 | DONE (batch 59) |
| [T-213](tasks/T-213.md) | Startup popup flashes on cold start (PO bug) | PO 11-23 | Medium | Sonnet | flutter-ui-engineer | — | G | 60 | DONE (batch 60) |
| [T-214](tasks/T-214.md) | Voice: remember online-recognizer consent, revocable in Settings | PO 11-23 | Medium | Sonnet | flutter-core-engineer | — | G | 60 | DONE (batch 60) |
| [T-215](tasks/T-215.md) | Mascot: wire payday, tap, pull, reading-messages and talk | PO 11-23 | Medium | Sonnet | flutter-ui-engineer | T-212 | G | 60 | DONE (batch 60) |
| [T-216](tasks/T-216.md) | Follow-up sweep FU-285 (app), FU-286, FU-287 code | FU | Medium | Sonnet | flutter-core-engineer | — | G | 60 | DONE (batch 60) |
| [T-217](tasks/T-217.md) | Follow-up sweep FU-285 backend | FU | Low | Sonnet | backend-engineer | — | G | 60 | DONE (batch 60) |
| [T-218](tasks/T-218.md) | Charts follow-ups: FU-286 rest and FU-284 scope notes | FU | Medium | Sonnet | flutter-ui-engineer | — | G | 61 | DONE (batch 61) |
| [T-219](tasks/T-219.md) | Copy deck clean-up: checker errors and the voice label | FU | Low | Sonnet | flutter-ui-engineer | — | G | 61 | DONE (batch 61) |
| [T-220](tasks/T-220.md) | Launch screen matches the app on a cold start | PO 11-23 | Medium | Sonnet | flutter-ui-engineer | T-213 | G | 61 | DONE (batch 61) |
| [T-221](tasks/T-221.md) | Backend and ops follow-ups: FU-263, FU-264 (1)(2) | FU | Medium | Sonnet | backend-engineer | — | B | 61 | DONE (batch 61) |
| [T-222](tasks/T-222.md) | App build and launch-route follow-ups: FU-264 (3), FU-272, FU-263 (a) | FU | Medium | Sonnet | flutter-core-engineer | — | D | 61 | DONE (batch 61) |
| [T-223](tasks/T-223.md) | Charts: drill header dates, Other rows, net-worth thin state | FU | Medium | Sonnet | flutter-ui-engineer | — | G | 62 | DONE (batch 62) |
| [T-224](tasks/T-224.md) | Launch frame follows the in-app theme choice | T-220 FU | Medium | Sonnet | native-platform-engineer | T-220 | D | 62 | DONE (batch 62) |
| [T-225](tasks/T-225.md) | Supply-chain pins and narrower secret-scan allowlists | FU | Medium | Sonnet | backend-engineer | — | B | 62 | DONE (batch 62) |
| [T-226](tasks/T-226.md) | Old follow-up triage FU-233..FU-237 | FU | Medium | Sonnet | flutter-core-engineer | — | G | 62 | DONE (batch 62) |
| [T-227](tasks/T-227.md) | Old follow-up triage FU-238..240, 248, 249, 258 | FU | Medium | Sonnet | flutter-core-engineer | — | G | 62 | DONE (batch 62) |
| [T-228](tasks/T-228.md) | Notifications: cancel paid bill reminder, Friday summary, safer action intents | FU-258 | High | Sonnet | native-platform-engineer | — | D | 62 | DONE (batch 62) |
| [T-229](tasks/T-229.md) | Pin CI/server-kit images by digest; FU-237a path | FU | Low | Haiku | boilerplate-engineer | — | B | 63 | DONE (batch 63) |
| [T-230](tasks/T-230.md) | Friday nudge and bill reminders survive a restart | FU | Medium | Sonnet | native-platform-engineer | T-228 | D | 63 | DONE (batch 63) |
| [T-231](tasks/T-231.md) | Emulator run: fix device flow, triage explorer findings, Rive on device | QA | Medium | Sonnet | flutter-ui-engineer | — | G | 64 | DONE (batch 64) |
| [T-232](tasks/T-232.md) | Mascot: all approved Motion Lab animations in zaghlol.riv + mood preview | PO 11-23 | High | Sonnet | flutter-ui-engineer | T-231 | G | 64 | DONE (batch 64) |
| [T-233](tasks/T-233.md) | SMS scenario on the emulator → transactions → charts, end to end | PO 11-24 | High | Sonnet | flutter-core-engineer | — | P | 65 | DONE (batch 65) |
| [T-234](tasks/T-234.md) | Send the SMS scenario to your own emulator (PO tool) | PO 11-24 | Low | Sonnet | flutter-core-engineer | T-233 | P | 65 | DONE (batch 65) |
| [T-235](tasks/T-235.md) | Explorer dead taps: bill Save, card Save/Hide, Licenses, merchants row | FU-292 | Medium | Sonnet | flutter-ui-engineer | — | G | 65 | DONE (batch 65) |
| [T-236](tasks/T-236.md) | Device tests: SMS while killed, ignored card, notification capture | QA | Medium | Sonnet | flutter-core-engineer | — | P | 66 | DONE (batch 66) |
| [T-237](tasks/T-237.md) | Device tests: add/edit/delete/undo, budget payday alert, reimbursement | QA | Medium | Sonnet | flutter-core-engineer | — | P | 66 | DONE (batch 66) |
| [T-238](tasks/T-238.md) | Device tests: export Gold/Free, language+digits, app lock, delete everything | QA | Medium | Sonnet | flutter-core-engineer | — | P | 66 | DONE (batch 66) |
| [T-239](tasks/T-239.md) | Explorer survives emulator faults; restores FlutterError.onError | QA | Low | Sonnet | flutter-core-engineer | — | P | 66 | DONE (batch 66) |
| [T-240](tasks/T-240.md) | PO SMS suite: 12 synthetic fixtures + parse-quality report | SMS-V2 | Low | Sonnet | parsing-engine-engineer | — | P | 67 | DONE (batch 67) |
| [T-241](tasks/T-241.md) | Card due reminders and statements are dues, never transactions | SMS-V2 / D-83 | High (C4) | Sonnet | parsing-engine-engineer | T-240 | P | 67 | DONE (batch 67) |
| [T-242](tasks/T-242.md) | Templates: HSBC card payment, Arab Bank purchases, trailing minus | SMS-V2 | Medium | Sonnet | parsing-engine-engineer | T-241 | P | 68 | DONE (batch 68) |
| [T-243](tasks/T-243.md) | Generic reader: last-4, counterparty, balance, cues, junk merchants | SMS-V2 | High | Sonnet | parsing-engine-engineer | T-241 | P | 68 | DONE (batch 68) |
| [T-244](tasks/T-244.md) | Real unread reason + shape signatures in SMS diagnostics | SMS-V2 | Medium | Sonnet | parsing-engine-engineer | T-243 | P | 69 | DONE (batch 69) |
| [T-245](tasks/T-245.md) | Card dues from notices into the dues reminders | D-83 | High | Sonnet | flutter-core-engineer | T-241 | A | 68 | DONE (batch 68) |
| [T-246](tasks/T-246.md) | Payday follows the salary (first of month, 3-month pattern, auto-set + Undo) | D-81 | High | Sonnet | flutter-core-engineer | — | A | 67 | DONE (batch 67) |
| [T-247](tasks/T-247.md) | Cycle after day 20 named as the next month | D-82 | Medium | Sonnet | flutter-core-engineer | T-246 | A | 69 | DONE (batch 69) |
| [T-248](tasks/T-248.md) | Parsing follow-ups (FU-298/299/300/305/306) | follow-ups | Medium | Sonnet | parsing-engine-engineer | — | P | 70 | DONE (batch 70) |
| [T-249](tasks/T-249.md) | Card dues follow-ups (FU-301…FU-304) | follow-ups | Medium | Sonnet | flutter-core-engineer | — | A | 70 | DONE (batch 70) |
| [T-250](tasks/T-250.md) | Old due reminders saved as spending: offer to remove (FU-295) | D-83 | High (C4) | Sonnet | flutter-core-engineer | — | A | 70 | DONE (batch 70) |
| [T-251](tasks/T-251.md) | Backend follow-ups (FU-004/010/052/059/063/064/116) | follow-ups | Medium | Sonnet | backend-engineer | — | B | 71 | DONE (batch 71) |
| [T-252](tasks/T-252.md) | Lint and core follow-ups (FU-029/031/032/033/038/076) | follow-ups | Medium | Sonnet | flutter-core-engineer | — | C | 71 | DONE (batch 71) |
| [T-253](tasks/T-253.md) | Copy follow-ups (FU-027/039/040) | follow-ups | Low | Sonnet | flutter-ui-engineer | — | U | 71 | DONE (batch 71) |
| [T-254](tasks/T-254.md) | Native capture hardening follow-ups | follow-ups | High (C4) | Opus | native-platform-engineer | — | N | 72 | DONE (batch 72) |
| [T-255](tasks/T-255.md) | Core follow-ups (FU-110/113/114/126/138/144) | follow-ups | Medium | Sonnet | flutter-core-engineer | — | A | 72 | DONE (batch 72) |
| [T-256](tasks/T-256.md) | Parsing follow-ups (FU-051/078/084/118) | follow-ups | Medium | Sonnet | parsing-engine-engineer | — | P | 72 | DONE (batch 72) |
| [T-257](tasks/T-257.md) | Ingest/diagnostics minors (FU-313/314/317) | follow-ups | Low | Sonnet | parsing-engine-engineer | — | P | 73 | DONE (batch 73) |
| [T-258](tasks/T-258.md) | Lint minors (FU-309…FU-312) | follow-ups | Low | Sonnet | flutter-core-engineer | — | C | 73 | DONE (batch 73) |
| [T-259](tasks/T-259.md) | Native follow-ups (FU-332, FU-113 native) | follow-ups | Medium | Sonnet | native-platform-engineer | — | N | 73 | DONE (batch 73) |
| [T-260](tasks/T-260.md) | Till receipts (pharmacy) read: amount around the total label, wider labels, clear empty states | PO report 2026-11-25 | High | Sonnet | parsing-engine-engineer | — | P | 74 | DONE (batch 74) |
| [T-261](tasks/T-261.md) | PO pharmacy receipt: total on a shared row, no city/hotline/seller as merchant | PO report 2026-11-25 | Medium | Sonnet | parsing-engine-engineer | T-260 | P | 75 | DONE (batch 75) |
| [T-262](tasks/T-262.md) | Arabic: شهر instead of دورة everywhere | US-P01 / D-84 | Low | Sonnet | flutter-ui-engineer | — | — | 76 | DONE (batch 76) |
| [T-264](tasks/T-264.md) | Scan a receipt with the camera; dev-only "what I read" view | US-P03 (+ aid for US-P06) | Medium | Sonnet | flutter-ui-engineer | — | — | 76 | DONE (batch 76) |
| [T-265](tasks/T-265.md) | InstaPay transactions show "InstaPay" then the person's name | US-P04 | Medium | Sonnet | flutter-ui-engineer | — | — | 76 | DONE (batch 76) |
| [T-267](tasks/T-267.md) | Receipt totals are cross-checked; restaurant layout fixtures (PO receipt 2) | US-P06 | Medium | Sonnet | parsing-engine-engineer | — | — | 76 | DONE (batch 76) |
| [T-271](tasks/T-271.md) | A salary in any currency is salary income and can drive the payday | US-P10 / D-85 | Medium | Sonnet | flutter-core-engineer | — | — | 76 | DONE (batch 76) |
| [T-272](tasks/T-272.md) | Exchanged money reaches the EGP month, counted once (multi-currency slice 1) | US-P11 / D-86 | High (C4) | Sonnet | flutter-core-engineer | — | A | 78 | DONE (batch 78) |
| [T-273](tasks/T-273.md) | Android OCR: Arabic-model noise must not replace good Latin lines (receipt read as 1,558) | US-P06 | High | Sonnet | native-platform-engineer | — | N | 78 | DONE (batch 78) |
| [T-274](tasks/T-274.md) | Mascot: stray patch at the thumbs-up arm; bigger bird on Home | US-P07 | Medium | Sonnet | flutter-ui-engineer | — | U | 78 | DONE (batch 78) |
| [T-275](tasks/T-275.md) | Voice: first recording stops at once with "didn't hear anything" | PO report 2026-11-26 | Medium | Sonnet | flutter-core-engineer | — | A | 78 | DONE (batch 78) |
| [T-276](tasks/T-276.md) | Mascot: tap switches animation smoothly | US-P07 | Medium | Sonnet | flutter-ui-engineer | T-274 | U | 78 | DONE (batch 78) |
| [T-277](tasks/T-277.md) | More Zaghlol tips (how-to, smart features, funny) | PO 2026-11-26 | Low | Sonnet | flutter-ui-engineer | — | U | 78 | DONE (batch 78) |
| [T-278](tasks/T-278.md) | Home: EGP main page + small currency cards (multi-currency slice 2) | US-P11 / D-86 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 79 | DONE (batch 79) |
| [T-279](tasks/T-279.md) | Per-currency view screen + "budget in USD?" offer | US-P11 / D-86 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U2 | 79 | DONE (batch 79) |
| [T-280](tasks/T-280.md) | "≈ total in EGP" line on Home + rate sheet (bank rate first) | US-P11 / D-86 | High (C4) | Sonnet | flutter-core-engineer | — | A | 79 | DONE (batch 79) |
| [T-281](tasks/T-281.md) | An exchange is one row; delete/undo as one unit (FU-364/365) | US-P11 / D-86 | High (C4) | Opus | flutter-core-engineer | — | T | 79 | DONE (batch 79) |
| [T-282](tasks/T-282.md) | Insights and Ask agree with Home on exchanges; SRS updates (FU-367) | US-P11 / D-86 | Standard (C2) | Sonnet | flutter-core-engineer | — | I | 79 | DONE (batch 79) |
| [T-283](tasks/T-283.md) | Insights in-and-out chart draws exchanges as their own bars | US-P11 / D-86 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U | 80 | DONE (batch 80) |
| [T-284](tasks/T-284.md) | Home-screen widget "+USD" hint | US-P11 / D-86 | Medium (C3) | Sonnet | native-platform-engineer | — | N | 80 | DONE (batch 80) |
| [T-285](tasks/T-285.md) | Export "pair" column for exchange/transfer legs | US-P11 / D-86 | Standard (C2) | Sonnet | flutter-core-engineer | — | E | 80 | DONE (batch 80) |
| [T-286](tasks/T-286.md) | Safe cross-channel exchange merge + bulk actions on an exchange row (FU-383/384) | US-P11 / D-86 | High (C4) | Opus | flutter-core-engineer | — | T | 80 | DONE (batch 80) |
| [T-287](tasks/T-287.md) | Batch 79 minors (FU-379…382, FU-385) | US-P11 / D-86 | Standard (C2) | Sonnet | flutter-core-engineer | — | A | 80 | DONE (batch 80) |
| [T-288](tasks/T-288.md) | UI follow-ups: exchange chart colour, selection count, no Rive preload under reduce motion (FU-386/390/374) | follow-ups | Standard (C2) | Sonnet | flutter-ui-engineer | — | U | 81 | DONE (batch 81) |
| [T-289](tasks/T-289.md) | Exchange follow-ups: per-currency balance-rise threshold, cold-start overlay, statement vs manual exchange (FU-366/369/370) | D-86 | High (C4) | Sonnet | flutter-core-engineer | — | A | 81 | DONE (batch 81) |
| [T-290](tasks/T-290.md) | Android OCR merge minors (FU-371/376/377/378) | T-273 | Medium (C3) | Sonnet | native-platform-engineer | — | N | 81 | DONE (batch 81) |
| [T-291](tasks/T-291.md) | Export pair-kind batching, widget line two fits, voice comment (FU-388/387/373) | follow-ups | Standard (C2) | Sonnet | flutter-core-engineer | — | E | 81 | DONE (batch 81) |
| [T-292](tasks/T-292.md) | Batch 81 small follow-ups (FU-391…FU-394) | follow-ups | Standard (C2) | Sonnet | flutter-core-engineer | — | A | 82 | DONE (batch 82) |
| [T-293](tasks/T-293.md) | Haptic patterns synced with animations (Android + iOS) | D-87 | Medium (C3) | Sonnet | native-platform-engineer | — | N | 83 | DONE (batch 83) |
| [T-294](tasks/T-294.md) | Payday celebration sheet (option B), once per salary, cash salary switch | D-87 | Medium (C3) | Sonnet | flutter-ui-engineer | T-293 API | U | 83 | DONE (batch 83) |
| [T-295](tasks/T-295.md) | "Saved!" toast with the bird after saving (place 1) | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | T-293 API | U2 | 83 | DONE (batch 83) |
| [T-296](tasks/T-296.md) | Bird place 2: sleeping bird on empty lists, detective on the review list | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U | 84 | DONE (batch 84) |
| [T-297](tasks/T-297.md) | Bird place 4: bird while the app works (scan, Ask, import/backup) | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U2 | 84 | DONE (batch 84) |
| [T-298](tasks/T-298.md) | Haptics follow app settings; toast margin follows real bar height (FU-397/402) | follow-ups | Standard (C2) | Sonnet | flutter-core-engineer | — | A | 84 | DONE (batch 84) |
| [T-299](tasks/T-299.md) | Android OCR small amounts + cancel vibration on background (FU-395/397) | follow-ups | Standard (C2) | Sonnet | native-platform-engineer | — | N | 84 | DONE (batch 84) |
| [T-300](tasks/T-300.md) | Vibrations too weak to feel (PO device report) | D-87 | Medium (C3) | Sonnet | native-platform-engineer | — | N | 85 | DONE (batch 85) |
| [T-301](tasks/T-301.md) | Tapping the bird changes the tip but doesn't animate (PO device report) | D-87 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 85 | DONE (batch 85) |
| [T-302](tasks/T-302.md) | Batch 83/84 small follow-ups (FU-399/401/402/403) | follow-ups | Standard (C2) | Sonnet | flutter-ui-engineer | — | U2 | 85 | DONE (batch 85) |
| [T-303](tasks/T-303.md) | Debug screen: try payday sheet, Saved toast, vibrations and bird moments | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U3 | 85 | DONE (batch 85) |
| [T-304](tasks/T-304.md) | Home bird tap: vibrate + a visible reaction on every tap (PO device report) | D-87 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 86 | DONE (batch 86) |
| [T-305](tasks/T-305.md) | Payday sheet: bird and coins centred as in design B | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U2 | 86 | DONE (batch 86) |
| [T-306](tasks/T-306.md) | Haptic roles for all shared buttons and controls (core UI) | D-87 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 87 | DONE (batch 87) |
| [T-307](tasks/T-307.md) | Haptics on feature screens' own buttons, long presses, deletes, form errors | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | T-306 API | U2 | 87 | DONE (batch 87) |
| [T-308](tasks/T-308.md) | Haptics and payday-sheet leftovers (FU-406/407/411/412/413) | D-87 | Standard (C2) | Sonnet | flutter-ui-engineer | — | U | 88 | DONE (batch 88) |
| [T-309](tasks/T-309.md) | Foreign purchase on an EGP card counted in EGP (bank amount, else today's rate ≈), fee as its own line, schema v8 | D-97 | High (C4) | Opus | flutter-core-engineer | — | A | 89 | DONE (batch 89) |
| [T-310](tasks/T-310.md) | Accounts and cards in another currency keep their own balance | D-98 | Medium (C3) | Sonnet | flutter-core-engineer | — | A2 | 89 | DONE (batch 89) |
| [T-311](tasks/T-311.md) | After SMS import: review accounts and cards one by one (option B) | D-99 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 89 | DONE (batch 89) |
| [T-312](tasks/T-312.md) | Account review can't save or skip; English default name; selected-chip colours (PO device report) | D-99 | Medium (C3) | Sonnet | flutter-ui-engineer | — | U | 99 | DONE (batch 99) |
| [T-372](tasks/T-372.md) | Card currency from evidence (EGP limit → EGP card); merge posted estimate with later billed SMS (FU-417) | D-100 | Critical (C4) | Opus | flutter-core-engineer | T-309 | I | 100 | DONE (batch 100) |
| [T-373](tasks/T-373.md) | «ده مش بتاعي» excludes the account from totals, with a message and Undo | D-100 | High (C3) | Sonnet | flutter-core-engineer | T-311 | A | 100 | DONE (batch 100) |
| [T-374](tasks/T-374.md) | "Bank fees" system category; conversion-fee rows go there (Lead assumption) | D-100 | Medium (C2) | Sonnet | flutter-core-engineer | T-309 | C | 100 | DONE (batch 100) |
| [T-375](tasks/T-375.md) | Convert foreign transfers and income when a card's currency is corrected (D-101; closes FU-457) | D-101 | Critical (C4) | Opus | flutter-core-engineer | T-372 | I | 101 | DONE (batch 101) |
| [T-376](tasks/T-376.md) | Convert foreign income and transfers at ingest on a card whose currency differs (FU-464; Lead assumption) | D-101 | Critical (C4) | Opus | flutter-core-engineer | T-375 | I | 102 | DONE (batch 102) |
| [T-377](tasks/T-377.md) | FX follow-ups: exact-match exchange auto-pair, salary original currency, safer merge, unpaired kept legs (FU-468…FU-471) | D-101 | Critical (C4) | Opus | flutter-core-engineer | T-376 | I | 103 | DONE (batch 103) |
| [T-378](tasks/T-378.md) | Account review still can't remember a reviewed card (id codec); selected buttons dark green per design (PO device report) | D-99 | High (C3) | Opus | flutter-core-engineer | T-312 | U | 104 | DONE (batch 104) |
| [T-379](tasks/T-379.md) | Splash: Captain Zaghlol logo instead of the plain app icon (Android 12+, < 12, iOS) | Brand | Medium (C2) | Sonnet | native-platform-engineer | — | N | 105 | DONE (batch 105) |
| [T-403](tasks/T-403.md) | Account review: link-target choices dark green when selected (PO device report; FU-476) | D-99 | Medium (C2) | Sonnet | flutter-ui-engineer | T-378 | U | 106 | DONE (batch 106) |
| [T-406](tasks/T-406.md) | Voice input waits longer (8 s to start, 4 s pauses, 90 s max), keeps listening across engine timeouts, Done button (PO device report) | Voice | High (C3) | Sonnet | flutter-core-engineer | T-275 | V | 107 | DONE (batch 107) |
| [T-422](tasks/T-422.md) | Voice stops sooner: 3 s pause ends, 6 s to start (PO device report) | Voice | Low (C1) | Sonnet | flutter-core-engineer | T-406 | V | 108 | DONE (batch 108) |
| [T-263](tasks/T-263.md) | Sharing an image to Zaghlol opens the scan, never "not implemented" | US-P02 | High | Sonnet | native-platform-engineer | — | — | 77 | DONE (batch 76) |
| [T-266](tasks/T-266.md) | Link a debit card to its bank account (one balance, set by the user) | US-P05 | High | Sonnet | flutter-core-engineer | — | — | 77 | DONE (batch 77) |
| [T-268](tasks/T-268.md) | Mascot animation matches the approved art; left hand not cut | US-P07 | Medium | Sonnet | flutter-ui-engineer | — | — | 77 | SUPERSEDED by T-274 (not merged) |
| [T-269](tasks/T-269.md) | Bank statement import UI: PDF or image → rows to confirm → saved | US-P08 (FU-262) | High | Sonnet | flutter-ui-engineer | — | — | 77 | DONE (batch 77) |
| [T-270](tasks/T-270.md) | Backup export works or says exactly why not | US-P09 | High | Opus | flutter-core-engineer | — | — | 77 | DONE (batch 77) |

## M9 — LLM helper

Batch order, lanes, PO-blocked items and the critical path: [`m9-llm-plan.md`](m9-llm-plan.md). Lanes: B backend · A app core · P parsing package · Q domain package · U UI + l10n · N native · Doc docs. Wave = planned batch.

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-322](tasks/T-322.md) | LLM contracts: plan schema, categorise result schema, shared vectors, API contract, fake fixtures | ASK-LLM / LLM-CAT | High | Sonnet | backend-engineer | — | B | 90 | DONE (batch 90) |
| [T-323](tasks/T-323.md) | Backend migration: LLM quota, spend, remote config, categorise tables | ASK-LLM / LLM-CAT | High (C4) | Sonnet | backend-engineer | — | B | 90 | DONE (batch 90) |
| [T-324](tasks/T-324.md) | ARB strings: copy-deck Part 4 (105 keys) | ASK-LLM | Low | Haiku | boilerplate-engineer | — | U | 90 | DONE (batch 90) |
| [T-325](tasks/T-325.md) | Given-name, honorific and business-word lists (assets) | LLM-CAT | Low | Haiku | boilerplate-engineer | — | P | 92 | DONE (batch 92) |
| [T-326](tasks/T-326.md) | What-if and saving-suggestion calculators (pure) | ASK-LLM | High (C4) | Sonnet | flutter-core-engineer | — | Q | 90 | DONE (batch 90) |
| [T-327](tasks/T-327.md) | Investment illustrations and D-93 bands (pure) | ASK-LLM / D-93 | High (C4) | Sonnet | flutter-core-engineer | — | Q | 91 | DONE (batch 91) |
| [T-328](tasks/T-328.md) | Client scrub and reference masker (pure) | ASK-LLM / D-92 | High (C4) | Sonnet | parsing-engine-engineer | — | P | 90 | DONE (batch 90) |
| [T-329](tasks/T-329.md) | Copy deck §4.12: automatic-category strings | LLM-CAT | Docs | Sonnet | ux-designer | — | Doc | 93 | DONE (batch 93) |
| [T-330](tasks/T-330.md) | Backend plan validator and template grammar | ASK-LLM | High | Sonnet | backend-engineer | T-322 | B | 91 | DONE (batch 91) |
| [T-331](tasks/T-331.md) | Dart plan types, phone validator, template grammar, number words | ASK-LLM | High | Sonnet | parsing-engine-engineer | T-322 | P | 91 | DONE (batch 91) |
| [T-332](tasks/T-332.md) | LLM gateway core, `Sensitive<T>`, OpenAI adapter, fake provider, resilience | ASK-LLM / LLM-CAT | High | Sonnet | backend-engineer | T-322 | B | 91 | DONE (batch 91) |
| [T-333](tasks/T-333.md) | Provider API keys from KMS secret stores | ASK-LLM | High (C4) | Opus | backend-engineer | T-332 | B | 93 | DONE (batch 93) |
| [T-334](tasks/T-334.md) | LLM flags, remote config, admin endpoint, ops CLI, sync `config` block (backend) | ASK-LLM / LLM-CAT | Medium | Sonnet | backend-engineer | T-322, T-323 | B | 92 | DONE (batch 92) |
| [T-335](tasks/T-335.md) | LLM quota store: Cairo month, tiers, account, idempotent commit, purge | ASK-LLM / LLM-CAT | High (C4) | Sonnet | backend-engineer | T-323 | B | 92 | DONE (batch 92) |
| [T-336](tasks/T-336.md) | Attestation for LLM endpoints: binding, staged modes, production guard | ASK-LLM / LLM-CAT | High (C4) | Opus | backend-engineer | T-322 | B | 93 | DONE (batch 93) |
| [T-337](tasks/T-337.md) | App: LLM flags and remote config store | ASK-LLM / LLM-CAT | Medium | Sonnet | flutter-core-engineer | T-322 | A | 92 | DONE (batch 92) |
| [T-338](tasks/T-338.md) | Vertex Gemini and Anthropic adapters | ASK-LLM | High | Sonnet | backend-engineer | T-332 | B | 94 | DONE (batch 94) |
| [T-339](tasks/T-339.md) | Spend ledger, USD 10 cap, 80 % alert, pause, metrics | ASK-LLM / LLM-CAT | High | Sonnet | backend-engineer | T-332, T-323, T-334 | B | 94 | DONE (batch 94) |
| [T-340](tasks/T-340.md) | App core/llm: consent, quota snapshot, attestation binding, gateway client | ASK-LLM / LLM-CAT | High (C4) | Opus | flutter-core-engineer | T-322, T-337, T-341 | A | 93 | DONE (batch 93) |
| [T-341](tasks/T-341.md) | Native: Play Integrity standard request + App Attest assertion over a hash | ASK-LLM / LLM-CAT | High (C4) | Sonnet | native-platform-engineer | — | N | 92 | DONE (batch 92) |
| [T-342](tasks/T-342.md) | Plan executor over repositories, per currency | ASK-LLM | High | Sonnet | flutter-core-engineer | T-331, T-326, T-327 | A | 93 | DONE (batch 93) |
| [T-343](tasks/T-343.md) | Ask flow orchestrator with outgoing-request proofs | ASK-LLM | High (C4) | Sonnet | flutter-core-engineer | T-328, T-331, T-340, T-342 | A | 94 | DONE (batch 94) |
| [T-344](tasks/T-344.md) | Template filler and app answer templates | ASK-LLM | Medium | Sonnet | flutter-core-engineer | T-331, T-324, T-342 | A | 95 | DONE (batch 95) |
| [T-345](tasks/T-345.md) | UI: consent sheet, "What I sent", S-71 row | ASK-LLM | Medium | Sonnet | flutter-ui-engineer | T-324, T-328, T-340 | U | 94 | DONE (batch 94) |
| [T-346](tasks/T-346.md) | UI: S-50 online-helper states | ASK-LLM | Medium | Sonnet | flutter-ui-engineer | T-324, T-343 | U | 95 | DONE (batch 95) |
| [T-347](tasks/T-347.md) | UI: answer views per plan, investment bands + disclaimer | ASK-LLM | Medium | Sonnet | flutter-ui-engineer | T-324, T-344 | U | 96 | DONE (batch 96) |
| [T-348](tasks/T-348.md) | Device E2E: online helper with a fake backend | ASK-LLM | Medium | Sonnet | flutter-core-engineer | T-345, T-346, T-347 | A | 97 | TODO |
| [T-349](tasks/T-349.md) | `POST /v1/ask/plan` pipeline, prompt, error codes, scrub tests | ASK-LLM | High (C4) | Sonnet | backend-engineer | T-330, T-332, T-334, T-335, T-336, T-339 | B | 95 | DONE (batch 95) |
| [T-350](tasks/T-350.md) | Evaluation harness: 40 questions, recorded CI run, live workflow | ASK-LLM / D-91 | High | Sonnet | backend-engineer | T-349, T-338 | B | 96 | DONE (batch 96) |
| [T-351](tasks/T-351.md) | Live provider evaluation run and provider choice | ASK-LLM / D-91 | Medium | Sonnet | backend-engineer (Lead triggers) | T-350, T-333 | B | — | BLOCKED (PO: provider accounts + keys) |
| [T-352](tasks/T-352.md) | `POST /v1/categorise` with answer cache | LLM-CAT | High (C4) | Sonnet | backend-engineer | T-349, T-323 | B | 96 | DONE (batch 96) |
| [T-353](tasks/T-353.md) | Feedback intake through sync, corrections review table, retention | LLM-CAT | High (C4) | Sonnet | backend-engineer | T-352, T-334 | B | 97 | DONE (batch 97) |
| [T-354](tasks/T-354.md) | Operator review admin endpoints and `zaghlol-ops llmcat` | LLM-CAT | Medium | Sonnet | backend-engineer | T-353 | B | 98 | TODO |
| [T-355](tasks/T-355.md) | Categorise eligibility rule (pure) | LLM-CAT | High (C4) | Sonnet | parsing-engine-engineer | T-325 | P | 94 | DONE (batch 94) |
| [T-356](tasks/T-356.md) | Drift migration: AI suggestions, queue, outbox kinds, `CategorySource.ai`, export | LLM-CAT | High (C4) | Opus | flutter-core-engineer | — | A | 91 | DONE (batch 91) |
| [T-357](tasks/T-357.md) | Categorizer AI tier and recategorizer | LLM-CAT | High (C4) | Opus | flutter-core-engineer | T-356 | A | 95 | DONE (batch 95) |
| [T-358](tasks/T-358.md) | Categorise queue and sender with outgoing-body proofs | LLM-CAT | High (C4) | Sonnet | flutter-core-engineer | T-355, T-356, T-340 | A | 96 | DONE (batch 96) |
| [T-359](tasks/T-359.md) | Right/Wrong actions, Undo, `llmCatFeedback` through sync | LLM-CAT | High | Sonnet | flutter-core-engineer | T-356, T-357, T-322 | A | 96 | DONE (batch 96) |
| [T-360](tasks/T-360.md) | ARB strings: automatic category (§4.12) | LLM-CAT | Low | Haiku | boilerplate-engineer | T-329 | U | 95 | DONE (batch 95) |
| [T-361](tasks/T-361.md) | UI: AI chip, ✓/✗ controls, picker, Undo | LLM-CAT | Medium | Sonnet | flutter-ui-engineer | T-359, T-360 | U | 97 | DONE (batch 97) |
| [T-362](tasks/T-362.md) | UI: discovery card, consent sheet, Settings row, counter | LLM-CAT | Medium | Sonnet | flutter-ui-engineer | T-358, T-360 | U | 97 | DONE (batch 97) |
| [T-363](tasks/T-363.md) | Device E2E: automatic category with a fake backend | LLM-CAT | Medium | Sonnet | flutter-core-engineer | T-361, T-362 | A | 98 | TODO |
| [T-364](tasks/T-364.md) | Docs: API/schema, BR-SYNC-03, ADR-027 amendment, privacy policy, store drafts | ASK-LLM / LLM-CAT | Docs | Sonnet | solution-architect | T-349, T-352, T-353 | Doc | 98 | TODO |
| [T-365](tasks/T-365.md) | Launch checklist for the three LLM flags | ASK-LLM / LLM-CAT | Docs/ops | — | Lead | T-348, T-351, T-354, T-363, T-364 | — | — | BLOCKED (PO: legal, provider, store accounts) |
| [T-369](tasks/T-369.md) | First Production deploy with stores, accounts and operators explicitly off (feature switches) | HOSTING | Medium (C3) | Sonnet | backend-engineer | T-205, T-206, T-207 | backend | — | DONE (#144) |
| [T-371](tasks/T-371.md) | Embedded workers with a store switched on: one coherent budget partition | HOSTING | Medium (C3) | Sonnet | backend-engineer | T-206, T-369 | backend | — | DONE (#145) |

## Blocked or external items
| ID | Task | Waiting for |
|---|---|---|
| [T-351](tasks/T-351.md) | Live LLM provider evaluation and choice | PO: provider accounts (OpenAI EU, Vertex AI EU, Anthropic) and keys as `llm-eval` environment secrets |
| [T-365](tasks/T-365.md) | LLM launch checklist (flags on in production) | PO/legal: OQ-ASK-01, OQ-ASK-03, OQ-LCAT-08, zero-retention grant, provider key in production KMS, Play Console + Integrity quota, App Store Connect |
| [T-366](tasks/T-366.md) | Provider id and display names in the signed sync `config` block (spec gap FU-425, 1a) | ASK-LLM / LLM-CAT | Medium | Sonnet | backend-engineer | T-334 | B | 97 | DONE (batch 97) |
| [T-367](tasks/T-367.md) | App: one terms provider from the synced config; 409 handling (spec gap FU-425/FU-431, 1b) | ASK-LLM / LLM-CAT | High | Sonnet | flutter-core-engineer | T-366 | A | 97 | DONE (batch 97) |
| [T-368](tasks/T-368.md) | Plan validators: strip placeholders before amounts; refuse `\p{N}` in mentions (spec gap FU-409, 2.0) | ASK-LLM | High | Sonnet | backend-engineer / parsing-engine-engineer | T-330, T-331 | B/P | 97 | DONE (batch 97) |
| [T-370](tasks/T-370.md) | Remove the lifetime product from the Gold offer (GOLD-PRICES) | GOLD | Medium | Sonnet | flutter-core-engineer / backend-engineer | T-145, T-130 | G | 98 | DONE (M9 merge) |
| [T-031](tasks/T-031.md) | Convert real SMS/notification/statement samples into synthetic fixtures (OQ-04/18) | Waiting for samples from product owner (OQ-04/OQ-18) |
| [T-127](tasks/T-127.md) | Price service: local Egyptian gold-market adapter, FX adapter, worker, override | Provider contract for local gold feed (D-41) needed before go-live; build continues with fakes |
| [T-140](tasks/T-140.md) | Infrastructure as code and deployment pipeline (staging, prod) | CR-03 / OQ-16: hosting provider & region + PDPL licence decision |
| [T-156](tasks/T-156.md) | Bank PDF statement import (CIB, NBE, QNB, Banque Misr) | Needs sample statements (OQ-04) |
| [T-157](tasks/T-157.md) | Online-bank statement import (Wise, Revolut, Monzo, bunq, N26) | Needs sample statements (OQ-04) |
| [T-058](tasks/T-058.md) | Native Egyptian-speaker review of the copy deck | External/human: product owner + native Egyptian reviewer |
| [T-059](tasks/T-059.md) | Compile the 600+ Egyptian merchant seed list (OQ-05) | External/human: product owner / content team (OQ-05) |
| [T-088](tasks/T-088.md) | Produce zaghlol.riv from the vector rig (illustrator) | External/human: illustrator (Rive) |

## Execution rules (Phase 5)
1. One task per sub-agent call; pass the task file path (CLAUDE.md §6).
2. C3/C4 tasks get their design note from `solution-architect` (Opus) before implementation starts.
3. Tasks in the same wave on different lanes run in parallel (see `parallelization.md`); conflict groups run one at a time.
4. Reviews per class: C1 Lead spot-check · C2 code-reviewer · C3 + test-engineer · C4 + security-privacy-reviewer.
5. Two failed reviews → bump one class and re-delegate.
6. Milestone exit: all tasks DONE + `docs/05-reviews/M#-release-check.md` on Android and iOS.

## Approval
| Role | Name | Decision | Date |
|---|---|---|---|
| Product owner | amr905 | ☑ Approved (v1.0) | 2026-11-03 |
| Product owner | amr905 | ☑ v1.1 revision (FU-api-decisions task impacts) — APPROVED | 2026-11-06 |

On approval, Phase 5 (implementation) starts with M0 wave 1.

## M10 — Plan ahead

Plan, lanes and batches: [`m10-plan-ahead-plan.md`](m10-plan-ahead-plan.md). Lanes as M9. **M10 batches are numbered M10-1, M10-2, … (branch `batch/<date>-m10-<n>`, report `docs/05-reviews/batch-m10-<n>.md`)** since 2026-12-04: the other Lead lane reused batch number 106. Wave numbers 106…110 in the table are the planned order only (106 = M10-1, 107 = M10-2, …). Task ids T-380…T-402 are reserved for M10.

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-380](tasks/T-380.md) | PLAN-AHEAD docs: SRS pointer rows, copy deck Part 5, design pointers | D-102…D-109 | Docs | Sonnet | ux-designer | — | Doc | 106 | DONE (batch M10-1) |
| [T-381](tasks/T-381.md) | Schema v9: goals, goal entries, fee type, fee notes, streak days, recaps (+ DAOs, migration tests) | D-102, D-104, D-105, D-106 | C4 | Opus | flutter-core-engineer | — | A | 106 | DONE (batch M10-1) |
| [T-382](tasks/T-382.md) | Goals domain: progress, needed per month, status, set-aside; `safeToSpend` takes a set-aside amount | D-102 | C3 | Sonnet | flutter-core-engineer | — | Q | 106 | DONE (batch M10-1) |
| [T-383](tasks/T-383.md) | Forecast domain: day series and tightest day | D-103 | C3 | Sonnet | flutter-core-engineer | — | Q | 106 | DONE (batch M10-1) |
| [T-384](tasks/T-384.md) | Streak and recap domain rules | D-105, D-106 | C3 | Sonnet | flutter-core-engineer | — | Q | 107 | DONE (batch M10-2) |
| [T-385](tasks/T-385.md) | Fee type classifier, registry `feeType` / included-fee support, fixtures | D-104 | C3 | Sonnet | parsing-engine-engineer | — | P | 106 | DONE (batch M10-1) |
| [T-386](tasks/T-386.md) | Goals repository; set-aside wired into Home, budget, Ask and the widget | D-102 | C4 | Sonnet | flutter-core-engineer | T-381, T-382 | A | 107 | DONE (batch M10-2) |
| [T-387](tasks/T-387.md) | Goals UI: S-47, S-48, S-49, Money block, "put towards a goal" on S-12 | D-102 | C2 | Sonnet | flutter-ui-engineer | T-386, T-380, T-402 | U | 108 | DONE (batch M10-3) |
| [T-388](tasks/T-388.md) | Forecast read model: start amount, dues, incomes, everyday figure | D-103 | C3 | Sonnet | flutter-core-engineer | T-383 | A | 107 | DONE (batch M10-2) |
| [T-389](tasks/T-389.md) | Forecast UI: S-26 and its entry points | D-103 | C2 | Sonnet | flutter-ui-engineer | T-388, T-380, T-402 | U | 109 | DONE (batch M10-4) |
| [T-390](tasks/T-390.md) | Ingestion: fee type on fee rows, fee notes, re-parse retyping | D-104 | C4 | Sonnet | flutter-core-engineer | T-381, T-385 | A | 108 | DONE (batch M10-3) |
| [T-391](tasks/T-391.md) | Fees UI: S-27, Overview fees card, fee line on S-12 | D-104 | C2 | Sonnet | flutter-ui-engineer | T-390, T-380, T-402 | U | 109 | DONE (batch M10-4) |
| [T-392](tasks/T-392.md) | Streak: day close job, recompute, settings | D-105 | C3 | Sonnet | flutter-core-engineer | T-381, T-384, T-386 | A | 108 | DONE (batch M10-3) |
| [T-393](tasks/T-393.md) | Home: next-due strip, streak card, hero "after bills and goals" line | D-105, D-102 | C2 | Sonnet | flutter-ui-engineer | T-392, T-388, T-380, T-402 | U | 109 | DONE (batch M10-4) |
| [T-394](tasks/T-394.md) | Recap: builder, storage, notification scheduling | D-106 | C3 | Sonnet | flutter-core-engineer | T-381, T-384 | A | 109 | DONE (batch M10-4) |
| [T-395](tasks/T-395.md) | Recap UI: S-28 story viewer, share templates, Trends row | D-106 | C2 | Sonnet | flutter-ui-engineer | T-394, T-380, T-402 | U | 110 | DONE (batch M10-5) |
| [T-396](tasks/T-396.md) | Setup: goal question suggestion and the finish-setup progress card | D-107 | C2 | Sonnet | flutter-ui-engineer | T-386, T-380 | U | 110 | DONE (batch M10-5) |
| [T-397](tasks/T-397.md) | Notifications, preferences and deep links for PLAN-AHEAD | D-102, D-103, D-106 | C2 | Sonnet | flutter-core-engineer | T-386, T-388, T-394 | A | 110 | DONE (batch M10-5) |
| [T-398](tasks/T-398.md) | Ask: local intents for goal left, fees paid, tightest day | FR-CHAT-06 | C3 | Sonnet | parsing-engine-engineer | T-386, T-388, T-390 | P | 110 | DONE (batch M10-5) |
| [T-399](tasks/T-399.md) | Backup, restore and export cover the PLAN-AHEAD data | FR-GOAL-09, FR-BAK-06 | C4 | Opus | flutter-core-engineer | T-381 | A | 109 | DONE (batch M10-4) |
| [T-400](tasks/T-400.md) | ARB strings for PLAN-AHEAD from copy deck Part 5 | D-102…D-107 | C1 | Haiku | boilerplate-engineer | T-380 | U | 107 | DONE (batch M10-2) |
| [T-401](tasks/T-401.md) | PLAN-AHEAD verification: integration flows, accessibility, performance budgets | D-102…D-107 | C2 | Sonnet | test-engineer | T-387, T-389, T-391, T-393, T-395, T-396, T-397 | A | 111 | DONE (batch M10-6) |
| [T-402](tasks/T-402.md) | Redraw the PLAN-AHEAD mockups against the real Home and Insights v2 | D-102…D-107 | Docs | Sonnet | ux-designer | — | Doc | 107 | DONE (batch M10-2) |
| [T-404](tasks/T-404.md) | Goals data rules: one goal per transaction, entries follow the live transaction, left-Savings, atomic assign, linked-account checks (FU-490…FU-493) | D-102 | C4 | Sonnet | flutter-core-engineer | T-386 | A | 108 | DONE (batch M10-3) |
| [T-405](tasks/T-405.md) | Forecast: card dues by start type, overdue dues on day 0, typed empty result | D-103 | C3 | Sonnet | flutter-core-engineer | T-388 | A | 108 | DONE (batch M10-3) |

## M11 — Charts plus

Plan, lanes, batches and the departures from the tech spec's suggested split: [`m11-charts-plus-plan.md`](m11-charts-plus-plan.md). Lanes as M10 (Doc · A app core/data/Ask engine · Q domain package · P parsing + Ask grammar · U UI + ARB). **Batches are M11-1…M11-4 (branch `batch/<date>-m11-<n>`, report `docs/05-reviews/batch-m11-<n>.md`); the Wave column names the batch.** T-421 is built last on the assembled M11-4 branch. `ChartsPlusGate.enabled` stays `false` on `main` until T-421. Task ids T-407…T-421 are reserved for M11.

| ID | Title | Story | Cx | Model | Agent | Depends on | Lane | Wave | Status |
|---|---|---|---|---|---|---|---|---|---|
| [T-407](tasks/T-407.md) | Charts-plus domain rules: compare maths, pace and top-day rules, public `cycleNamed` | D-110, D-112 | C3 | Sonnet | flutter-core-engineer | — | Q | M11-1 | DONE (batch M11-1) |
| [T-408](tasks/T-408.md) | Ask grammar: `paceDrivers`, `monthEndLeft`, `topSpendDay`, intent suppression, regression phrases (+ FU-529 m-2, m-3) | FR-CHAT-11 | C3 | Sonnet | parsing-engine-engineer | — | P | M11-1 | DONE (batch M11-1) |
| [T-409](tasks/T-409.md) | Chart repository: places in a category, in-category value rule, no-place sum, currencies with activity; `ChartsPlusGate` (+ FU-522) | D-110, D-111 | C3 | Sonnet | flutter-core-engineer | — | A | M11-1 | DONE (batch M11-1) |
| [T-410](tasks/T-410.md) | ARB strings for CHARTS-PLUS (55 keys from UX §7) | D-110…D-113 | C1 | Haiku | boilerplate-engineer | — | U | M11-1 | DONE (batch M11-1) |
| [T-411](tasks/T-411.md) | Redraw the three CHARTS-PLUS mockups (Arabic light, True Black, English) | D-110…D-113 | Docs | Sonnet | ux-designer | — | Doc | M11-1 | DONE (batch M11-1) |
| [T-412](tasks/T-412.md) | Chart drills list exactly the rows the chart counts (`chartScope`) | FR-CHT-19 | C3 | Sonnet | flutter-core-engineer | T-409 | A | M11-2 | DONE (batch M11-2) |
| [T-413](tasks/T-413.md) | Compare read model: compared periods, providers, remembered choice, currency list | D-110 | C3 | Sonnet | flutter-core-engineer | T-407, T-409 | A | M11-2 | DONE (batch M11-2) |
| [T-414](tasks/T-414.md) | Category page (S-29) read model, tip rule and one source for "left of budget" | D-111 | C3 | Sonnet | flutter-core-engineer | T-407, T-409 | A | M11-2 | DONE (batch M11-2) |
| [T-415](tasks/T-415.md) | Ask engine: bound requests (`askResolved`) and answers for pace, month end and top spend day | FR-CHAT-08…10 | C3 | Sonnet | flutter-core-engineer | T-407, T-408, T-409, T-410 | A | M11-2 | DONE (batch M11-2) |
| [T-416](tasks/T-416.md) | Better empty state (C-45): preview shape and progress; inflation "have" and "places" fixes | D-113 | C2 | Sonnet | flutter-ui-engineer | T-409, T-410, T-411 | U | M11-2 | DONE (batch M11-2) |
| [T-417](tasks/T-417.md) | Ask from a chart: bound chips that never reach the online helper, Ask pushed over S-21, chip row C-44 (+ FU-529 m-1) | D-112, FR-CHAT-07 | C4 | Sonnet | flutter-core-engineer | T-415, T-410, T-411 | A | M11-3 | DONE (batch M11-3) |
| [T-418](tasks/T-418.md) | Category page S-29, its entry points and the shared Zaghlol note (C-43) | D-111 | C2 | Sonnet | flutter-ui-engineer | T-414, T-412, T-410, T-411 | U | M11-3 | DONE (batch M11-3) |
| [T-419](tasks/T-419.md) | CHARTS-PLUS docs: SRS pointer rows, copy deck Part 6, design pointers | D-110…D-114 | Docs | Sonnet | ux-designer | T-410 | Doc | M11-3 | DONE (batch M11-3) |
| [T-420](tasks/T-420.md) | Compare on the chart detail (C-42 columns with ghost bars, tooltip band, C-43 line, control) | D-110 | C3 | Sonnet | flutter-ui-engineer | T-413, T-417, T-418, T-410, T-411 | U | M11-4 | DONE (batch M11-4) |
| [T-421](tasks/T-421.md) | CHARTS-PLUS verification: flows, accessibility, performance budgets; gate on | D-110…D-113 | C2 | Sonnet | test-engineer | T-407…T-420 | A | M11-4 (last) | DONE (batch M11-4) |

## M12 — Fix-up after the real-screen tour (2026-12-08)

The PO reported the new features were not right and delegated every pending decision to the Lead. Verification: `docs/05-reviews/verify-real-screens.md`.

| Task | Title | Class | Model | Agent | Status |
|---|---|---|---|---|---|
| [T-434](tasks/T-434.md) | "Mark as a fee" moves to Fees and restores; fee rows from SMS get Fees | C4 | Opus | flutter-core-engineer | DONE (batch M12-2) |
| [T-423](tasks/T-423.md) | Goal alerts: milestones and "a bit behind" | C3 | Sonnet | flutter-core-engineer | DONE (batch M12-1) |
| [T-424](tasks/T-424.md) | Arabic percent sign «٪» app-wide | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-1) |
| [T-425](tasks/T-425.md) | Charts: row bars, compare tooltip and labels, chips, zero-line, uncategorised label | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-1) |
| [T-426](tasks/T-426.md) | Recaps under Trends, viewer above the tab bar, streak card tap | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-1) |
| [T-427](tasks/T-427.md) | Dues: overdue bills, digits and money signs on the forecast | C3 | Sonnet | flutter-core-engineer | DONE (batch M12-2) |
| [T-428](tasks/T-428.md) | Goals: gold wording, target year, edit sheet digits, archived badge | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-1) |
| [T-429](tasks/T-429.md) | Ask answers: no-place biggest expense, currency names, compared dates, category left | C3 | Sonnet | flutter-core-engineer | DONE (batch M12-2) |
| [T-430](tasks/T-430.md) | Category page and Home: budget link, other-currency budget, overlap, prompt cap, names | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-1) |
| [T-431](tasks/T-431.md) | Transfers into savings are not a place | C3 | Sonnet | flutter-core-engineer | DONE (batch M12-1) |
| [T-432](tasks/T-432.md) | CSV export = transactions only | C1 | Sonnet | flutter-core-engineer | DONE (batch M12-2) |
| [T-435](tasks/T-435.md) | Second tour: recap header digits, forecast and saved-per-month label overlaps | C2 | Sonnet | flutter-ui-engineer | DONE (batch M12-3) |
| [T-433](tasks/T-433.md) | Emulator explorer covers every new screen | C2 | Sonnet | test-engineer | DONE (batch M12-3) |
| [T-436](tasks/T-436.md) | Weekly summary screen, opened by the Friday notification and from Insights | C2 | Opus (Lead session) | — | DONE (batch 109) |
