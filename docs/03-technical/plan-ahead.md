# Plan ahead: technical specification (PLAN-AHEAD)

| | |
|---|---|
| Status | **APPROVED by the PO 2026-12-03 04:31 Cairo**, including the four changes in §8 |
| Date | 2026-12-03 |
| Requirements | `docs/01-requirements/plan-ahead.md` (D-102…D-109; PO reconfirmed 2026-12-03 03:49) |
| Design | `docs/02-design/plan-ahead-ux.md` (§11 is the pass against the app; PO said "continue" 2026-12-03 04:26) |
| Decision | [ADR-028](adr/ADR-028-plan-ahead-local-switches.md): local switches, not remote flags (changes A-71) |
| Written against | `main` at `89ac0f7` (schema v8, Insights v2, setup engine T-097/T-104, fee rows T-309) |

## 0. In one paragraph

Everything here runs on the phone. **No backend change, no new endpoint, nothing new leaves the phone** (BR-SYNC-03 untouched; the privacy contract test needs no new allowance). One additive schema step (v8 → v9) adds goals, goal entries, a fee type, fee notes, streak days and recaps. Four small pure-Dart domain modules hold the rules; five feature folders hold data access and UI. Two existing functions change: `safeToSpend` gains a "set aside" amount, and the setup-suggestion engine gains a `goal` kind.

## 1. Where the code goes

| Piece | Location | Notes |
|---|---|---|
| Goal maths | `packages/zaghlol_domain/lib/goals/` | pure; needed-per-month, status, set-aside sum, gold in milligrams |
| Forecast | `packages/zaghlol_domain/lib/forecast/` | pure; day series, tightest day |
| Streak | `packages/zaghlol_domain/lib/streak/` | pure; day verdict, run length, best |
| Recap | `packages/zaghlol_domain/lib/recap/` | pure; card selection from figures |
| Fee type | `packages/zaghlol_parsing/lib/fees/fee_type.dart` | event + keyword → type |
| Features | `app/lib/features/{goals,forecast,fees,streak,recap}/{data,domain,presentation}` | Riverpod, as CLAUDE.md §8 |
| DAOs | `app/lib/core/db/daos/{goals,goal_entries,fee_notes,streak_days,recaps}_dao.dart` | |
| Schema | `app/lib/core/db/schema/financial_e.drift`, `migrations/v9_plan_ahead.dart` | frozen step, like v8 |

Existing code touched: `safe_to_spend.dart` and its two callers (`budget/application/cycle_overview.dart`, `ask/application/plan_executor.dart`); `onboarding/application/contextual.dart` and `setup_steps.dart`; `home/presentation/cards/home_cards_view.dart` (`FinishSetupCard`); `home_screen.dart` (two new slots); `insights/presentation/v2/overview_tab.dart`, `coming_up_card.dart`, `trends_tab.dart`; `accounts/presentation/money_tab.dart`; `notifications/domain/notification_types.dart`; `settings/presentation/preferences_screen.dart`; `packages/zaghlol_parsing/lib/chat/ask_grammar.dart`; `ingestion/application/ingest_raw_messages.dart` (fee type on the fee row); `transactions/.../transaction_detail_*`; `share_cards`; `widgets_bridge`.

## 2. Schema v9 (additive)

Conventions as `database-schema.md`: ULID text keys, integer minor units + ISO currency, civil dates as `YYYY-MM-DD` text, CHECKs on every column as in the existing `.drift` files.

```sql
CREATE TABLE goals (
  id TEXT NOT NULL PRIMARY KEY,
  name TEXT NOT NULL,                              -- 1–30 chars; unique among active goals (in code)
  icon TEXT NOT NULL,                              -- slug from the fixed set (UX-A-12)
  unit TEXT NOT NULL CHECK (unit IN ('money','gold')),
  currency TEXT,                                   -- money goals; NULL for gold
  karat INTEGER CHECK (karat IN (18,21,24)),       -- gold goals; NULL for money
  target_minor INTEGER,                            -- money: minor units; gold: milligrams
  target_date TEXT,                                -- optional
  planned_minor INTEGER NOT NULL DEFAULT 0,        -- per month, same unit as target
  reserve INTEGER NOT NULL DEFAULT 1,              -- FR-GOAL-05 "take it out of my daily limit"
  linked_account_id TEXT REFERENCES accounts(id) ON DELETE SET NULL,   -- FR-GOAL-03
  status TEXT NOT NULL CHECK (status IN ('active','reached','archived')),
  sort_order INTEGER NOT NULL DEFAULT 0,
  reached_at INTEGER, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
  CHECK ((unit = 'money' AND currency IS NOT NULL AND karat IS NULL)
      OR (unit = 'gold'  AND currency IS NULL     AND karat IS NOT NULL))
);

CREATE TABLE goal_entries (
  id TEXT NOT NULL PRIMARY KEY,
  goal_id TEXT NOT NULL REFERENCES goals(id) ON DELETE CASCADE,
  kind TEXT NOT NULL CHECK (kind IN ('manual','txn','withdraw')),
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),   -- goal's unit; sign comes from kind
  txn_id TEXT REFERENCES transactions(id) ON DELETE CASCADE,   -- kind = 'txn' (EC-75)
  asset_id TEXT REFERENCES assets(id) ON DELETE SET NULL,      -- gold goals: the holding it came from
  entry_date TEXT NOT NULL,                        -- civil date, ≤ today
  note TEXT, created_at INTEGER NOT NULL,
  UNIQUE (goal_id, txn_id)
);
CREATE INDEX ix_goal_entries_goal_date ON goal_entries(goal_id, entry_date);

ALTER TABLE transactions ADD COLUMN fee_type TEXT
  CHECK (fee_type IS NULL OR fee_type IN ('fx','atm','transfer','wallet','card','late','other'));
-- only on rows with direction = 'fee' (checked in code and by a test, not by a table CHECK: additive step)

CREATE TABLE fee_notes (                           -- a fee stated inside a transaction's own amount (BR-FEE-02)
  txn_id TEXT NOT NULL PRIMARY KEY REFERENCES transactions(id) ON DELETE CASCADE,
  fee_minor INTEGER NOT NULL CHECK (fee_minor > 0),
  currency TEXT NOT NULL,
  fee_type TEXT NOT NULL CHECK (fee_type IN ('fx','atm','transfer','wallet','card','late','other'))
);

CREATE TABLE streak_days (
  day TEXT NOT NULL, currency TEXT NOT NULL,
  limit_minor INTEGER NOT NULL, spend_minor INTEGER NOT NULL,
  kept INTEGER NOT NULL CHECK (kept IN (0,1)),
  closed_at INTEGER NOT NULL,
  PRIMARY KEY (day, currency)
);

CREATE TABLE recaps (
  period_start TEXT NOT NULL, currency TEXT NOT NULL,
  payload TEXT NOT NULL,                           -- JSON of figures and ids only; text is rendered from l10n when shown
  created_at INTEGER NOT NULL, seen_at INTEGER,
  PRIMARY KEY (period_start, currency)
);
```

**Why two places for fees.** A fee charged on its own is already a `transactions` row with `direction = 'fee'` (T-309 for FX fees; template event `fee` for others) and is already counted in spend. It only needs a type. A fee that the message says is *inside* the charged amount must not become a second row, or spend would double. It goes in `fee_notes`, which no spend query reads. The radar is the union of both.

**Migration v8 → v9** (`migrations/v9_plan_ahead.dart`, frozen): five `CREATE TABLE`, two `CREATE INDEX`, one `ALTER TABLE … ADD COLUMN`, then one backfill: `UPDATE transactions SET fee_type = 'fx' WHERE direction = 'fee' AND dedupe_key LIKE 'fxfee|%'`; other existing fee rows get `'other'` and are re-typed by the re-parse job where the raw message is still held. No table rebuild. Usual guard: encrypted pre-migration copy, restore on failure, dump + migration tests for v8 → v9 and v1 → v9. **Take the version number from `main` right before the task starts** (two Lead lanes are active).

**Settings keys** (typed accessors in `core/settings`): `streak.show` (bool, default on), `streak.best` (int), `forecast.warn_below.<CUR>` (minor, default 0), `notif.goals`, `notif.tight_day`, `notif.monthly_recap` (default on). The goal question uses the existing `setup_suggestions_handled` with slug `goal`. `fired_alerts.kind` gains `goal_milestone`, `goal_behind`, `forecast_low`, `recap_ready`, `streak_milestone`.

*As built (T-381, schema v9):* tables in `app/lib/core/db/schema/financial_e.drift`, frozen step `core/db/migrations/v9_plan_ahead.dart`, dump `app/drift_schemas/app_database/drift_schema_v9.json`. Beyond the SQL above, every column carries the CHECK style of the other `.drift` files (typeof integer, ±(2^53 − 1) ranges, three-letter currency, NUL-free text, real dates; `goals.name` 1–30 without control characters, `icon` a `[a-z0-9_]` slug, `goal_entries.note` 1–200, `recaps.payload` a JSON object ≤ 16 KiB, `streak_days.limit_minor` ≥ 0, `spend_minor` signed, `sort_order` 0–1,000,000), plus two table CHECKs: `goal_entries` `(kind = 'txn') = (txn_id IS NOT NULL)` and `goals` `status <> 'reached' OR reached_at IS NOT NULL`. The second index is `ix_goal_entries_txn (txn_id) WHERE txn_id IS NOT NULL`. The backfill sets `'fx'` on fee rows whose key starts with `fxfee|`, then `'other'` on every other fee row (soft-deleted ones too); nothing else changes. DAOs: `core/db/daos/{goals,goal_entries,fee_notes,streak_days,recaps}_dao.dart` and `TransactionsDao.setFeeType` (fee rows only). The per-currency key is `forecast.warn_below.<code in lower case>` (setting keys are `[a-z0-9_.]`), accessor `Settings.forecastWarnBelow(currency)`. The five tables are in the backup table list (`snapshot_tables.dart`); T-399 adds the round-trip tests (see below).

**Backup and export.** New tables and keys must be part of backups (FR-GOAL-09, FR-BAK-06). The backup task checks how table lists are declared in `features/backup` and adds them, bumping `contentsVersion` only if the format needs it; restore of an older backup simply has no goals. CSV / Excel export (Gold) gains two sheets: goals, goal entries.

*As built (T-399):* no backup format change and no `contentsVersion` bump. The snapshot is the whole database minus the device tables, so the five tables and `transactions.fee_type` travel; settings travel whole (the `settings` table plus `settings.json`, any key matching `[a-z0-9_.]{1,64}`, at most 4,096), so new keys such as `recap.built_through` need no backup change. A backup from v1–v8 restores through the migration steps with the five tables empty. A goal entry whose transaction or goal is missing fails `PRAGMA foreign_key_check` (run before staging, after migrating and after carrying device state), so the restore is refused as `corruptContents` and the live database is untouched; nothing is dropped. An entry whose transaction is soft-deleted restores as stored and stays uncounted. Export (`export_import/application/export.dart`, data in `export_import/data/goals_export_source.dart`): when at least one goal exists (any status), the xlsx workbook gains the sheets `Goals` and `Goal entries`, and CSV writes `zaghlol-goals-<date>.csv` and `zaghlol-goal-entries-<date>.csv` after the unchanged transactions file. After a backed-out save dialog no further file is offered. Goal columns: `id, name, icon, unit, currency, karat, target, planned_per_month, saved, target_date, reserve, linked_account_id, status, sort_order, reached_at_utc, created_at_utc`. Entry columns: `id, goal_id, date, kind, amount, unit, currency, transaction_id, note`. Entries are the counted ones (the T-404 live join: a `txn` entry shows its live transaction's amount and date). Amounts are exact decimals in the goal's unit (money in its currency's exponent; gold as grams with three decimals from milligrams), with ASCII digits as in the transactions sheet. `saved` is empty when it doesn't count (a hidden linked account).

**Sizing.** A heavy user after two years: goals < 50 rows, entries < 2,000, streak days ≈ 730, recaps ≈ 24, fee notes < 1,000. Under 0.3 MB.

## 3. Rules and algorithms

All money is `Money` (integer minor units); gold is integer **milligrams**. No `double` anywhere.

### 3.1 Set aside and safe-to-spend (BR-GOAL-01, BR-BUD-03)
```
setAside(currency, period) = Σ over goals g: status = active, reserve = 1, unit = money, g.currency = currency
                             of max(0, g.planned − Σ entries of g dated inside the period (manual + txn − withdraw, floor 0))
safeToSpend(budget, spend, setAside, period, today)
  = null                      if budget is null or 0            (unchanged, EC-24)
  = floor(max(0, budget − spend − setAside) ÷ daysRemaining)
```
`setAside` becomes a required named parameter of `safeToSpend`, so both callers must pass it and the compiler finds any new one. Gold goals never set money aside. A goal linked to an account (FR-GOAL-03) sets aside nothing: its money is already out of the spending accounts.

### 3.2 Goal progress and status (BR-GOAL-02…04)
```
saved      = linked ? balance of the linked account (same currency, D-98; hidden account → goal shows "not counted", D-101)
                    : Σ manual + Σ txn − Σ withdraw                     (never below 0; a withdraw above saved is refused)
monthsLeft = number of budget periods whose start is ≥ today's period start and ≤ target_date     (≥ 1)
needed     = ceil((target − saved) ÷ monthsLeft)
behind     = target_date set AND needed > (planned > 0 ? planned : average of the last 3 periods' net entries)
reached    = saved ≥ target → status 'reached', reached_at, one proud moment (fired_alerts 'goal_milestone', 100)
```
Milestones 25 / 50 / 75 / 100 fire once each per goal. A transaction assigned to a goal is re-categorised to the Savings bucket through the normal category path (BR-GOAL-03), so budgets and the 50/30/20 chart need no special case. Deleting the transaction removes the entry by the foreign key.

### 3.3 Forecast (BR-FCST-01…03)
Horizon: today … last day of the current period (`PaydaySchedule`, D-81/D-82), at most 35 days. Per currency.
```
start    = Σ fresh balances (account_balances.as_of ≤ 7 days old, A-72) of the accounts counted in Home's liquid figure
           — else (any balance missing or stale) the period's budget left, and the screen says which (FR-FCST-05)
dues(d)  = recurring occurrences due on d (subscriptions, bills, instalments, card dues: the list behind upcomingDuesProvider)
income(d)= expected salary entry (salary plan) and certificate payouts falling on d
goals    = setAside(currency, period), taken on day 0 (today): the cautious reading
everyday = floor(net spend of the last 3 full periods, leaving out transactions linked in recurring_occurrences
                 and transactions assigned to goals ÷ days in those periods)
           — fewer than 3 full periods: the Overview pace figure (insights/domain/pace.dart) for the current period
left(0)  = start − goals − dues(today) + income(today)
left(i)  = left(i−1) − everyday − dues(d_i) + income(d_i)
tightest = argmin left(i);  warn when min < forecast.warn_below
```
`dues` already excludes paid occurrences. A due is never also in `everyday` because matched occurrences are left out of the average (BR-FCST-03). A `card_due` item counts as a due only when the start is the real balances; with the budget-left start it is left out, because the card's purchases are already inside the period's spend. A due whose date has passed and is not paid is counted on day 0 (the oldest unpaid charge of each item). The read returns a typed result: a view, or an empty reason (`disabled`, `noStart`, `nothingComing`).
Estimated amounts (a bill with no fixed amount: mean of its last 3 charges) carry an `estimated` flag for the "≈" in the list.

### 3.4 Fee type (FR-FEE-01, FR-FEE-08)
`feeTypeOf(templateEvent, feeText, parentEvent) → FeeType`, pure, in this order:
1. the template's own `feeType` field (new optional registry key; `tools/registry_lint` accepts and validates it);
2. the parent's event: `card_purchase_fx` → `fx`; `atm_withdrawal` → `atm`; `instapay_out` / `transfer_out` → `transfer`; wallet cash-out events → `wallet`;
3. keyword table (Arabic and English, in the same file): سحب / ATM → `atm`; تحويل / transfer / InstaPay → `transfer`; مصاريف سنوية / annual / إدارية / admin / كشف حساب → `card`; تأخير / late → `late`;
4. else `other`.

*As built (T-434):* `atm` is shown as "ATM at another bank", so whichever step names `atm`, it stands only when the fee text has an other-bank cue (`other bank`, `other banks`, `another bank`, `non nbe`, بنك آخر / بنك تاني / بنوك أخرى, folded); otherwise it is a fee on the user's card, `card` (Lead decision 2026-12-08). The NBE ATM templates (which carry `feeType: atm` and never name the machine's bank) therefore give `card`. Rows already stored keep their type. At ingest, a fee notice (template event `fee`) gets the event hint `sys:fees` (`ingestEventCategoryOf`, `ingest_rules.dart`): like the Cash / InstaPay hints it applies only when the category is live and never beats a user rule; without `sys:fees` the row stays uncategorised.

Included-in-amount detection is per template (a named group `feeIncluded` or a template flag); the generic parser never creates a `fee_notes` row (too easy to get wrong). Radar totals: `Σ fee rows (posted, not deleted, not reversed) + Σ fee_notes`, per currency and period; a refunded fee (EC-80) drops out through the existing offset links.

### 3.5 Streak (BR-STK-01/02)
Days are closed at app open, oldest first, from the day after the last closed day up to yesterday (bounded to 35 days back; older gaps are skipped, not guessed).
```
limit(day) = floor(max(0, budget − spendBefore(day) − setAsideAtDay) ÷ daysRemainingFrom(day))      // the figure Home showed that morning
spend(day) = net spend on that civil day, leaving out recurring-matched and goal-assigned transactions
kept       = spend(day) ≤ limit(day)
```
On `TransactionsChanged` touching the last 7 days, those rows are recomputed. Current run = consecutive `kept` days ending yesterday (today is shown as open). Days with no budget are not written and break nothing: the run counts only written days and a gap of unwritten days ends it. `streak.best` only grows. Milestones 7 / 14 / 30 fire once each per run length.

### 3.6 Recap (FR-RCP-01…06)
Built at the first app open on or after the new period's first day, for the period just ended, if it has ≥ 14 days with at least one captured or logged transaction (A-74). One row per currency with activity; the primary currency opens first. Payload (figures only): income, net spend, saved basis points; top merchant by visit count (`catalog_merchant_id` or `merchant_norm`) and count; weekday with the lowest spend; category with the largest absolute change vs the previous period (id, basis points); goal entries total. Card selection and the good / hard month copy set are decided by the pure `recap` module from those figures: hard = net spend > income or over the overall budget. The "recap ready" notification is scheduled at each app open for the next period's first morning **only when the running period already qualifies**, so it cannot fire for a recap that will not exist.

## 4. Home, onboarding, notifications, Ask
- **Setup engine:** `SetupSuggestionKind` gains `goal('goal','suggestGoal')`, offered last, when ≥ 5 transactions exist (A-77) and no goal exists. The card reuses `SuggestionCard` with chips. `FinishSetupCard` takes the full step list of the platform and the done set (`setupStepSlugs` filtered per platform) and renders C-41; no change to how steps are stored.
- **Home slots:** `HomeNextDueStrip` (reads the same repository call as `upcomingDuesProvider`, 7-day window) and `HomeStreakCard`, both after `HomeReviewPill`; both return nothing when empty, filtered by card, or switched off.
- **Notifications:** three `NotificationType` values with their settings toggles and kinds; all go through the existing scheduler, so quiet hours, lock-screen redaction and hide-amounts already apply. Tight-day: scheduled for 19:00 the evening before the tightest day when it is below the threshold (moved to the next allowed minute after quiet hours rules).
- **Ask:** three intents in `ask_grammar.dart` (`goalLeft`, `feesPaid`, `tightestDay`), answered by read models in the features above. They are local intents, so they run before the online helper and change nothing in what it may send. **Goal names are user text and are never added to the helper's facts or placeholders.**
- **Widget:** `widget_snapshot_builder` passes the same `setAside` so the widget shows the same daily figure as Home.
- **Share:** recap cards are new templates in `share_cards`, amounts hidden by default as today.

## 5. Privacy and security
- No network use. Goal names, entries, streak days and recaps live only in the encrypted database and in the user's own encrypted backups.
- Nothing from these tables is logged: `diag_log` gets event codes only (e.g. `goal_created`, `recap_built`), no names, amounts or merchants.
- Merchant contributions and the LLM features are untouched; the recap's top merchant is read locally and never queued.
- Share images are created only on the user's action, amounts hidden by default (FR-SHR-02).

## 6. Performance
Home must not get slower: the set-aside sum is one indexed query cached with the cycle summary and invalidated on goal or entry changes; the strip and streak card read cached values. Forecast: ≤ 35 days × dues, computed off the UI isolate with the existing DB isolate, target < 50 ms at 50k transactions. Streak close: ≤ 35 small queries once per day. Recap build: one pass over the period, once per period. Existing CI budgets (`performance-budgets.md`) gain: Home first frame unchanged; S-26 open < 300 ms at 50k rows.

## 7. Tests
- **Domain (unit + property):** set-aside never negative and never exceeds planned; `safeToSpend` monotone in `setAside`; needed × monthsLeft ≥ remaining; forecast series equals a brute-force day loop; no due counted twice; streak recompute is idempotent; recap card selection per data shape. Gold maths in milligrams.
- **Migration:** v8 → v9 and v1 → v9 on populated fixtures; backfill sets `fx` on T-309 rows; failure restores the v8 file.
- **Parsing:** ≥ 2 synthetic fixtures per fee type, Arabic and English; included-fee templates create a note and no second row.
- **UI:** widget and golden tests in `ar` and `en`, light and True Black, with hide-amounts on; 130 % text.
- **Integration:** goal → set aside → Home figure → widget; due → strip → S-26; period rollover → recap → share.
- **Privacy contract test:** unchanged allow-list must still pass (proves nothing new is sent).

## 8. What this changes in the approved requirements (PO to confirm)
| # | Change | Why |
|---|---|---|
| 1 | **A-71: no remote flags for these features.** They ship switched on by constants in the app (ADR-028). | Remote flags read OFF until the app has reached the server and whenever the snapshot is stale. Offline-first features would vanish for users with no connection. |
| 2 | **A-73: no new category.** The system category «رسوم» (`sys:fees`) already exists; fee rows use it. | Already built (T-309). |
| 3 | The "tight day" check and the recap run when the app is opened, not in the background. | No background execution budget is spent; notifications are scheduled ahead at open time. |
| 4 | Fees inside an amount are recognised only for templates that state it, never by the generic parser. | A wrong guess would misreport fees. |

## 9. Risks and open points
| Risk | Handling |
|---|---|
| Schema version taken by the other lane | Take v9 from `main` at task start; the step is additive and re-numberable |
| Balances are often missing or stale, so the forecast starts from "budget left" for many users | The screen says which start it used; accuracy improves with banks that state balances |
| `safeToSpend` change touches the number users trust most | Required parameter (compile-time), tests on both callers and the widget, golden of Home with and without goals |
| Recap needs data quality (merchant names) | Card omitted when the top merchant is unnamed or below 3 visits |
| Backup contents declaration not yet read in detail | First step of the backup task; restore tests with and without goals |
| Mockups predate the design pass | Redraw before UI tasks (`plan-ahead-ux.md` §11.6) |

## 10. Suggested task shape (for Phase 4, not a board yet)
1. C4 — schema v9 + DAOs + migration tests. 2. C3 — goals domain + `safeToSpend` change + callers + widget. 3. C2 — S-47 / S-48 / S-49 + Money block. 4. C3 — forecast domain + S-26 + entry points. 5. C3 — fee type (parsing, registry lint, ingest) + backfill. 6. C2 — S-27 + Overview card + S-12 fee line. 7. C3 — streak domain + close job + Home card + next-due strip. 8. C3 — recap builder + S-28 + share templates. 9. C2 — setup engine `goal` kind + C-41 card. 10. C2 — notifications + settings + Ask intents. 11. Docs — copy deck merge; C1 ARB generation. 12. C4 — backup / export coverage. 13. Tests — goldens, integration, performance. Roughly 13–16 tasks, three batches.
