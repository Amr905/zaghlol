# Plan ahead: savings goals, forecast, fees radar, streak, monthly recap, setup card — SRS addendum (PLAN-AHEAD)

| | |
|---|---|
| Document | `docs/01-requirements/plan-ahead.md` (addendum to `requirements.md`; sibling of `ask-llm.md`, `llm-categorise.md`) |
| Version | 0.1 — features chosen and detail approved by the PO on 2026-12-03 (Cairo), **in a session that worked on an out-of-date copy of the docs**; ported here with new IDs; port notes and D-109 **reconfirmed by the PO 2026-12-03 03:49** |
| Date | 2026-12-03 |
| Source | PO requests 2026-12-03 02:26–03:41 (Cairo) from the proposals canvas https://claude.ai/artifact/MVEPYaqqn31cYR4KD5yxfG |
| Decisions | **D-102** savings goals · **D-103** forecast · **D-104** fees radar · **D-105** Home streak + next-due strip · **D-106** monthly recap · **D-107** finish-setup card + goal question · **D-108** deferred items · **D-109** release timing (first release, reconfirmed) |
| Design | `docs/02-design/plan-ahead-ux.md`, copy `docs/02-design/plan-ahead-copy.md` |
| Later | `docs/01-requirements/future-plans.md` (FP-01…FP-05) |

IDs: **FR-GOAL-##**, **FR-FCST-##**, **FR-FEE-##**, **FR-RCP-##**, plus FR-HOME-07/08, FR-ONB-13/14, FR-CHAT-06, FR-NTF-04, **BR-GOAL / BR-FCST / BR-FEE / BR-STK**, A-69…A-78, EC-74…EC-82, OOS-20…OOS-24. Tier: F = Free, G = Gold.

## 0. Port notes — read first

The session that wrote this worked from a folder on the PO's PC that turned out to be an old copy (SRS v1.4, no code). The PO approved the requirements and the design there. This file is that content moved onto `main`'s numbering and checked against what is already built. Differences from what the PO saw:

| # | What changed in the port | Why |
|---|---|---|
| 1 | **"Discreet mode" (eye button that hides amounts) is dropped.** | Already built: D-67, FR-HOME-06, T-187 (merged #77). The new screens must follow it (mask `****`, currency kept). |
| 2 | **Fees radar reuses the fees the parser already records** (direction `fee`, FX fee rows of D-97 / T-309). New work is the fee *type*, the screen and the tip. | The old copy had no fee capture. |
| 3 | **Finish-setup** builds on `setup_progress` and the Settings row (FR-ONB-11, T-104). New work is the Home card with progress and two extra steps (payday, backup). | Already partly built. |
| 4 | **Recap and forecast follow D-81 / D-82 / D-84**: payday follows the salary; a period starting after day 20 carries the next month's name; Arabic says «شهر», never «دورة». | Decided after the old copy. |
| 5 | **Forecast inputs** include auto-detected bills (D-72) and card dues kept as dues (D-83). | Same. |
| 6 | **Per-currency views** follow the hybrid design (D-86): EGP main view, one card per other currency. | Same. |
| 7 | New chat intents (FR-CHAT-06) are **local rule intents**; the LLM helper (ASK-LLM) is untouched. | ASK-LLM shipped after the old copy. |
| 8 | Decision, assumption and edge-case numbers are new (the old session used D-48…D-56, which were taken). | Collision with `main`. |

**Reconfirmed by the PO on 2026-12-03 03:49 (Cairo)** — both points below: first release stands (option a), and rows 1–3 are accepted.

*What was asked:*
- **D-109 release timing.** The PO chose "first release" after the Lead said none of the plan's tasks had started. That was wrong: the board was about 90 % done. Choosing "first release" now means holding a nearly finished app for this work. Options: (a) first release as chosen; (b) first update after launch, behind the remote flags (A-71).
- Rows 1–3 above (dropping what already exists).

## 1. Decisions

| ID | Decision |
|---|---|
| D-102 | **Savings goals — «الحصّالة»**: the user sets goals with a target and an optional date, in any currency or in grams of gold. What is planned for goals this month is set aside before "safe to spend today". Zaghlol only records progress; it never moves money. |
| D-103 | **Cash-flow forecast — «الأيام الجاية»**: a day-by-day estimate of the money left until the next payday, from known dues, expected income and usual spending; it points out the tightest day. Always labelled an estimate. |
| D-104 | **Fees radar — «رادار الرسوم»**: fees and charges already captured from messages are grouped by type and totalled per month, with one tip. |
| D-105 | **Home: streak and next-due strip**: a streak of days at or under the safe daily spend, and a "next due" strip that opens the forecast. |
| D-106 | **Monthly recap — «حصاد الشهر»**: a story-style recap of the finished month, shareable with amounts hidden by default. |
| D-107 | **Onboarding: finish-setup card and goal question on Home**: a card with setup progress ("3 of 5") and one optional card «بتحوّش لحاجة؟» that leads into a goal. Contextual cards, not onboarding steps (D-21 stands). |
| D-108 | **Deferred**: gameya ledger, "Can I afford it?", IOU ledger, iPhone test message, one free statement import for iPhone — `future-plans.md` FP-01…FP-05; OOS-20…OOS-24. |
| D-109 | **Release timing: first release.** Chosen by the PO on 2026-12-03 and reconfirmed at 03:49 (Cairo) after the correction in §0, knowing the board is about 90 % done. The remote flags (A-71) stay as a safety switch, on at launch. |

## 2. Entitlements (adds to SRS §5.2)

| Capability | Free | Gold |
|---|---|---|
| Savings goals in any currency | ✔ (A-69) | ✔ |
| Savings goals in grams of gold | — | ✔ (A-69) |
| Forecast, fees radar, monthly recap | ✔ (A-70) | ✔ |
| Streak, next-due strip, finish-setup card, goal question | ✔ | ✔ |

## 3. Functional requirements

### Home and onboarding
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-HOME-07 | **Streak card** (D-105): consecutive days at or under the safe daily spend (BR-STK-01), the last 7 days as dots, and the user's best run. Can be switched off in Preferences. | S | F | A broken streak is shown neutrally — no warning colour and no shaming copy (FR-L10N-04). |
| FR-HOME-08 | **"Next due" strip** (D-105): the nearest bill, installment or card payment due in the next 7 days; tap opens the forecast (FR-FCST-01). | S | F | Hidden when nothing is due in 7 days. |
| FR-ONB-13 | **Finish-setup card on Home** (D-107): while setup steps remain, Home shows a card with progress ("2 of 4") and the steps the app already tracks (`setup_progress`): on Android bank messages, notifications, cards review, app lock; on iPhone Shortcuts, cards review, app lock. Payday and backup are not steps (D-81 sets payday; backup keeps its suggestion card, A-65). Each open step has a one-tap action; finished steps show a tick. | S | F | Steps are per platform (Android: SMS + notifications; iOS: Shortcut check). The card disappears when all steps are done or when the user dismisses it, and never returns after dismissal; the same list stays in Settings → "Finish setup" (FR-ONB-11). It never blocks Home and asks for no number the user can't skip (D-21). |
| FR-ONB-14 | **Goal question** (D-107): once, on Home, a card asks "بتحوّش لحاجة؟" with ready choices (e.g. Umrah, phone, wedding, emergencies, something else). A choice opens "new goal" with the name and icon filled in (FR-GOAL-01). | S | F | Shown only after the first transactions are visible (A-77), never together with a system permission prompt; can be dismissed for good; hidden while the goals flag is off (A-71). Choices come from the copy deck. |
| FR-CHAT-06 | New intents (D-102…D-104): goal progress ("فاضلي كام على العمرة؟"), fees paid over a period ("دفعت رسوم كام الشهر ده؟"), and the tightest day before payday. | S | F | Same rules as FR-CHAT-01/03: one figure per currency, never a made-up number; forecast answers are marked "≈". |
| FR-NTF-04 | Extra local notifications (D-102, D-103, D-106): goal milestone reached, goal falling behind its date, forecast low-day warning, monthly recap ready. | S | F | Each type can be switched off; quiet hours (FR-NTF-02), lock-screen hiding (FR-NTF-03) and hide-amounts mode (FR-HOME-06, D-67) apply. |

### Savings goals — «الحصّالة» (GOAL) — D-102
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-GOAL-01 | Create, edit, archive and delete a goal: name, icon, target (an amount in any ISO currency, **or** grams of gold with a karat), optional target date, optional planned contribution per cycle. | M | F/G | Name 1–30 characters; target > 0; target date in the future; gold-gram goals are Gold (A-69). |
| FR-GOAL-02 | Progress is recorded by: (a) a manual "I put this aside" entry; (b) assigning a captured transaction or self-transfer to the goal (e.g. a transfer to a savings account); (c) a withdrawal from the goal. | M | F | Each entry is dated and editable; assigning a transaction never changes its amount or account (BR-GOAL-03). |
| FR-GOAL-03 | Optionally link a goal to one account, so the account's balance is the goal's progress. | C | F | An account can be linked to one goal only. |
| FR-GOAL-04 | Each goal shows saved / target, percentage, what is left, the amount needed per cycle to reach the date, and a status (on track / behind — BR-GOAL-02) with one catch-up suggestion. | M | F | Example: 9,500 of 30,000, 6 cycles left → 3,417 per cycle needed. |
| FR-GOAL-05 | Planned contributions not yet made this cycle are **set aside from the safe daily spend** (BR-BUD-03, BR-GOAL-01). The user can turn this off per goal. | M | F | Example: 2,200 left, 7 days, 310 still planned for goals → 270 per day (instead of 314). Home says the figure is "after bills and goals". |
| FR-GOAL-06 | Goals overview: total saved **per currency / unit** (never summed across currencies — BR-FX-02), list of goals, and Captain Zaghlol's line. | M | F | EGP goals and a gold-gram goal show as two figures; a combined figure only in the ≈ view (FR-CUR-04). |
| FR-GOAL-07 | Gold-gram goals: progress in grams from the gold holdings the user assigns to the goal (FR-WLT-02); an EGP value appears only as "≈" at the latest price (FR-WLT-03). | S | G | Works offline with the last known price and its date. |
| FR-GOAL-08 | Captain Zaghlol celebrates 25 / 50 / 75 / 100 % and nudges gently when a goal is behind. | S | F | Lines from the approved copy deck; never shaming (FR-L10N-04). |
| FR-GOAL-09 | Goals and their entries are part of backups (FR-BAK-06) and of the CSV / Excel export (Gold). | M | F/G | Restore brings back goals, entries and their links to transactions. |

### Cash-flow forecast — «الأيام الجاية» (FCST) — D-103
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-FCST-01 | Forecast screen: for each day from today to the day before the next payday (35 days at most), the estimated money left, **per currency** (primary currency first). | M | F | Works offline; RTL and LTR; follows hide-amounts mode (FR-HOME-06, D-67). |
| FR-FCST-02 | Inputs (BR-FCST-01): known dues (subscriptions, installments, card payments, recurring bills — §7.11), planned goal contributions (FR-GOAL-05), expected income (salary on payday from the detected pattern, certificate payouts — FR-WLT-04) and expected everyday spending (BR-FCST-02). | M | F | An item counted as a known due is not also counted in everyday spending (BR-FCST-03). |
| FR-FCST-03 | Highlight the tightest day; when any day's estimate falls below a threshold (default 0, user can change it) show a calm Captain Zaghlol message and, if enabled, a notification (FR-NTF-04). | M | F | One warning per cycle per low day. |
| FR-FCST-04 | List of upcoming items with date, amount and source; estimated amounts carry "≈"; tapping an item opens its bill, installment or asset. | M | F | — |
| FR-FCST-05 | Starting point: the known balances of the accounts in the liquid balance (FR-HOME-01). If balances are unknown or older than 7 days (A-72), the forecast starts from the cycle's "left" figure and says so. | M | F | The screen always states which starting point was used. |
| FR-FCST-06 | Every forecast figure is labelled an estimate; it is never shown as a balance and never recommends a product. | M | F | "≈" on all forecast amounts; simple standard-Arabic disclaimer line. |

### Fees radar — «رادار الرسوم» (FEE) — D-104
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-FEE-01 | Fee types: ATM withdrawal at another bank's machine; transfer fee (InstaPay / bank transfer); foreign-currency or international transaction fee; wallet cash-out or transfer fee; card or account fee (annual, admin, statement); late-payment fee; other. | M | F | Types are data, so a new one needs no app release beyond templates. |
| FR-FEE-02 | Fees radar screen: total fees this cycle **per currency**, change against the previous cycle, split by type (count and amount), and the fee transactions. | M | F | Empty state when no fees were found. |
| FR-FEE-03 | One tip computed from the user's own data (e.g. "6 withdrawals from another bank's machine cost you 90 EGP"). No bank, product or provider is recommended by name (as D-38). | M | F | Text from templates with real values. |
| FR-FEE-04 | The user can mark or unmark any transaction as a fee and set its type; the choice can be remembered as a rule. | S | F | — |
| FR-FEE-05 | Only fees stated in a message or marked by the user are counted. Zaghlol does not estimate hidden fees (e.g. an exchange-rate markup that is not itemised). | M | F | No fee figure appears without a source transaction. |
| FR-FEE-06 | Fees count as spending under the system category «رسوم بنكية» / "Bank fees" (A-73) and are never counted twice (BR-FEE-02). | M | F | — |
| FR-FEE-08 | **Fee type**: the parser already records fees (direction `fee`; FX fee rows since D-97, T-309). This adds a fee *type*: when a message states a fee, commission or charge (e.g. «رسوم», «عمولة», «مصاريف», "fee", "charge", "commission"), or a separate fee message follows a transaction, keep the fee amount and currency as today, add the fee type (FR-FEE-01), and link it to the parent transaction when there is one. | M | F | ≥ 2 synthetic fixtures per fee type; a fee already included in the parent amount is not counted twice (BR-FEE-02). |
| FR-FEE-07 | Filter by card / account (FR-CARD-01) and by cycle, month or custom range. | S | F | — |

### Monthly recap — «حصاد الشهر» (RCP) — D-106
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-RCP-01 | When a budget cycle ends, build a recap of up to 5 cards from templates with the user's real values: share of income saved, most-visited merchant, quietest day of the week, biggest category change against the previous cycle, goals progress. | M | F | A card is left out when there is not enough data; no recap for a cycle with fewer than 14 days of data (A-74). |
| FR-RCP-02 | Story viewer: tap to move on, close at any time, progress marks at the top. | M | F | Honours Reduce Motion; RTL and LTR. |
| FR-RCP-03 | Any card can be shared through the share studio (FR-SHR-01) with "hide amounts" on by default (FR-SHR-02). | M | F | The shared image shows percentages only unless the user turns amounts on. |
| FR-RCP-04 | A "recap is ready" notification once per cycle (FR-NTF-04); recaps of the last 12 cycles stay reachable from Insights. | S | F | — |
| FR-RCP-05 | Copy comes from the approved copy deck: celebratory in a good month, neutral and encouraging in a hard one — never shaming. | M | F | Copy review checklist (FR-L10N-04). |
| FR-RCP-06 | Figures are per currency (primary currency by default); currencies are never mixed (BR-FX-02). | M | F | — |

## 4. Business rules

**BR-BUD-03 (amended by D-102):** safe daily spend = max(0, total budget − month's spend − goal amounts set aside (BR-GOAL-01)) ÷ days remaining including today.

### Savings goals
- **BR-GOAL-01** Amount set aside this cycle = sum, over active goals with "set aside" on, of max(0, planned contribution for the cycle − contributions already recorded in the cycle). Only goals in the same currency as the budget count.
- **BR-GOAL-02** Needed per cycle = what is left ÷ cycles remaining until the target date, rounded up. A goal is "behind" when its planned contribution (or, if none, the average of the last 3 cycles) is lower than that.
- **BR-GOAL-03** A transaction assigned to a goal belongs to the Savings bucket (BR-CAT-02) and does not count against Needs / Wants budgets. A manual "put aside" entry creates no transaction and changes no balance.
- **BR-GOAL-04** Withdrawals lower progress, never below 0. A completed or archived goal sets nothing aside.
- **BR-GOAL-05** Zaghlol never moves money for a goal (OOS-04).

### Forecast
- **BR-FCST-01** Estimate for day *d* = starting point (FR-FCST-05) + expected income up to *d* − known dues up to *d* − planned goal contributions up to *d* − expected everyday spending × days elapsed. Computed per currency.
- **BR-FCST-02** Expected everyday spending = average daily spend outside known dues over the last 3 cycles; with less than one full cycle of data, the current cycle's average (A-75). The exact method is set in Phase 3.
- **BR-FCST-03** An amount counted as a known due is excluded from the everyday-spending average.

### Fees
- **BR-FEE-01** A fee is linked to its parent transaction when one exists; otherwise it stands alone.
- **BR-FEE-02** If the parent amount already includes the fee, the fee is shown in the radar but not added again to spending. If it is charged separately, it is its own expense.
- **BR-FEE-03** Fee totals and comparisons are always within one currency (BR-FX-02).

### Streak
- **BR-STK-01** A day counts when that day's spend (BR-TXN-01, leaving out known dues under §7.11 and goal contributions) is at or under the safe daily spend as it stood at the start of the day. Days are closed at local midnight; transactions captured or edited later re-check the last 7 days. Days before a budget exists do not count.
- **BR-STK-02** A broken streak never triggers a warning, a notification or a "shocked" mascot state.

## 5. Edge cases
- EC-74 Goal in EGP while the budget is in another currency → nothing is set aside from that budget (BR-GOAL-01); the goal still tracks.
- EC-75 Transaction assigned to a goal is later deleted or re-categorised → the goal entry is removed and progress recalculated.
- EC-76 Goal target date passes unfinished → status "date passed", user is asked to move the date or keep saving; no alarm.
- EC-77 Forecast with no known balance → starts from the cycle "left" figure and says so (FR-FCST-05).
- EC-78 Payday not set → forecast runs to the end of the calendar month (A-43).
- EC-79 Fee message arrives before or without its parent transaction → stored as a stand-alone fee; linked if the parent arrives within 10 minutes.
- EC-80 Fee refunded by the bank → matched as a refund of the fee (BR-XFR-03) and removed from the radar total.
- EC-81 Phone clock or time zone changes → streak days are judged by local date at capture time; no day is counted twice.
- EC-82 Cycle with too little data → no recap and no notification (A-74).

## 6. Out of scope (adds to SRS §12)
| ID | Item | Reason |
|----|------|--------|
| OOS-20 | Gameya ledger «دفتر الجمعية» beyond today's manual gameya row (FR-SUB-03) | D-108 — `future-plans.md` FP-01 |
| OOS-21 | "Can I afford it?" «أقدر أشتريه؟» what-if comparison in Ask Zaghlol | D-108 — FP-02 |
| OOS-22 | IOU ledger «ليك وعليك» | D-108 — FP-03 |
| OOS-23 | iPhone "send yourself a test message" check of the Shortcut | D-108 — FP-04 |
| OOS-24 | One free statement import for iPhone users during onboarding | D-108 — FP-05 |

## 7. Assumptions (PO approved the old-numbered versions on 2026-12-03)
| ID | Assumption |
|----|------------|
| A-69 | Goals in any currency are Free with no limit on their number; goals in grams of gold are Gold, because gold holdings are Gold (FR-WLT-02). |
| A-70 | Forecast, fees radar and monthly recap are Free (growth goal D-08; charts are also open to Free today, CHARTS-FREE). |
| A-71 | Each of the five new features sits behind its own remote feature flag (FR-BE-05), so it can be held back if a problem appears; all are on at launch (D-109). |
| A-72 | A balance is "stale" for the forecast after 7 days without a message that states it. |
| A-73 | A system category «رسوم بنكية» / "Bank fees" is added to the catalog (Obligations bucket) — the system list grows by one. *(To check against the current catalog seed in Phase 3; no such category was found on `main`.)* |
| A-74 | A recap needs at least 14 days of captured data in the cycle. |
| A-75 | Everyday spending for the forecast uses the last 3 cycles; streak and forecast start only after a budget or payday exists. |
| A-76 | The recap covers the budget cycle (payday to payday), and is named by the D-82 rule (a period starting after day 20 carries the next month's name), like Home, charts and the weekly summary. |
| A-77 | The goal question appears once the user has at least 5 captured or logged transactions (the activation bar in §3.2). It is the last suggestion in the existing one-at-a-time order (payday, budget, backup, goal). *(Order added in the design pass, `plan-ahead-ux.md` §11.1.)* |
| A-78 | Finish-setup steps are the ones the app tracks today (Android: bank messages, notifications, cards review, app lock; iPhone: Shortcuts, cards review, app lock). Payday and backup are not steps. *(Changed in the design pass, `plan-ahead-ux.md` §11.1; PO to confirm.)* |

## 8. What this needs next
1. ~~PO reconfirms §0.~~ Done 2026-12-03 03:49.
2. `requirements.md` gets the pointer rows (change log, §2 decisions, §5.2, §6 scope, §12, §14) in the same docs task that merges this file.
3. ~~Design pass against the current app.~~ Done 2026-12-03: `plan-ahead-ux.md` §11 (awaits PO approval). Mockups still to redraw (§11.6).
4. Technical spec: `docs/03-technical/plan-ahead.md` + ADR-028, drafted 2026-12-03 (awaits PO approval; its §8 proposes changes to A-71 and A-73). Then tasks.
