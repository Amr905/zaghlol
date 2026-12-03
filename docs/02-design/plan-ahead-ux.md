# Plan ahead — UX (PLAN-AHEAD)

| | |
|---|---|
| Status | Approved by the PO on 2026-12-03 03:41 (Cairo) on an out-of-date copy of the design docs; ported, then **checked against the app on `main` on 2026-12-03 — §11 lists what that pass changed and overrides §1–§9 where they differ. §11 awaits PO approval** |
| Requirements | `docs/01-requirements/plan-ahead.md` (D-102…D-109) |
| Extends | S-10, S-12, S-20, S-24, S-40, S-50, S-60, S-70, S-72; adds **S-26, S-27, S-28, S-47, S-48, S-49** |
| Copy | `plan-ahead-copy.md` (to be merged into `copy-deck.md` by its task; run `copy_deck_check.py` then) |
| Mockups | Proposals canvas https://claude.ai/artifact/MVEPYaqqn31cYR4KD5yxfG — artboards 1, 3, 4, 5, 7 and "O5 + O7". Light theme, Arabic only; drawn before the port, so the Home artboard still shows the eye button as new (it exists, D-67) and masks with dots instead of `****` |
| Tokens | `05-theme-2026.md` §0; components `04-design-system.md` |

New ids used here: screens S-26…S-28, S-47…S-49; components C-37…C-41; journeys J-21…J-25; rule N-09; decisions UX-D-09…UX-D-14; assumptions UX-A-08…UX-A-13.

## 0. Screens added
| ID | Name (EN) | الاسم (AR) | Type | Tier | Requirements |
|----|-----------|-----------|------|------|--------------|
| S-26 | Days ahead (forecast) | الأيام الجاية | Screen | F | FR-FCST-01…06 |
| S-27 | Fees radar | رادار الرسوم | Screen | F | FR-FEE-01…08 |
| S-28 | Monthly recap | حصاد الشهر | Overlay (story) | F | FR-RCP-01…06 |
| S-47 | Savings goals | الحصّالة | Screen | F/G | FR-GOAL-04/06/08 |
| S-48 | Goal detail | تفاصيل الهدف | Screen | F/G | FR-GOAL-02…05/07 |
| S-49 | Add / edit goal | هدف جديد | Sheet | F/G | FR-GOAL-01, FR-ONB-14 |

## 1. Home and transaction detail

### S-10 Home — PLAN-AHEAD additions (D-105, D-107)
**Adds:** streak card (FR-HOME-07, BR-STK), next-due strip (FR-HOME-08), finish-setup card with progress (FR-ONB-13), goal question (FR-ONB-14). The hero's support line changes when goals set money aside (FR-GOAL-05). Mockups: canvas artboards 5 and "O5 + O7".

```
┌──────────────────────────────┐
│ ⚙  👁          (All cards ▾) │  eye = existing hide-amounts toggle (D-67)
│ Good evening                  │
├──────────────────────────────┤
│ Safe to spend today           │  C-11
│   270 EGP                     │  `****` when amounts are hidden
│ After bills and goals · 7 days to payday │  line changes only when goals set aside > 0
│ ━━━━━━━━━━━━━━━──             │
│ Income · Spent · Left         │  C-10 ×3 (masked when amounts are hidden)
├──────────────────────────────┤
│ ~~~ mascot banner           × │  C-14 (unchanged)
│ ⚠ 3 need your review       ▸ │  unchanged
│ ┌ Finish setup      3 of 5 ─┐ │  C-41 (until done or dismissed)
│ │ ━━━━━━━──                 │ │
│ │ ✓ Zaghlol reads bank msgs │ │
│ │ ✓ Cards reviewed          │ │
│ │ ✓ Payday set              │ │
│ │ ○ App lock        [Turn on]│ │
│ │ ○ Free backup     [Do it] │ │
│ └───────────────────────────┘ │
│ 📅 Next: valU instalment in 3 days  −1,250 ▸ │ next-due strip → S-26
│ ┌ 🔥 5 days in a row under your limit · best 9 ┐ │ C-39 streak card
│ │  ✓ ✓ ✓ ✓ ✓ ◌ ·   (Sat … Fri)               │ │
│ └────────────────────────────────────────────┘ │
│ ┌ Saving for something? ────┐ │  goal question, once (apricot = Zaghlol's voice)
│ │ (Umrah)(Phone)(Wedding)(Emergencies)(Something else) │
│ └───────────────────────────┘ │
│ Recent                See all ▸│
└──────────────────────────────┘
```
**Order and crowding (UX-D-09):** hero → mascot banner → review pill → finish-setup card → next-due strip → streak card → goal question → Recent. At most **two** prompt-type cards (payday suggestion, finish-setup, goal question, backup suggestion) show at once; the others wait. The streak card and next-due strip are status, not prompts, and don't count.

**Interactions**
- **Finish-setup card:** a step's button runs that step (system permission, S-06, payday stepper, app-lock toggle, S-66). × dismisses the card for good (dialog-free; C-19 snackbar "You can finish from Settings" with Undo). Same list in Settings → Finish setup.
- **Next-due strip:** tap → S-26 scrolled to that item.
- **Streak card:** tap → small sheet explaining the rule in one sentence (BR-STK-01) and a link to Preferences to switch it off.
- **Goal question:** a choice → S-49 with name and icon filled in; × dismisses for good.
**Validation:** none.
**States**
- *Amounts hidden* — all C-04 money text shows `****` (same width class, no layout jump); the hero bar and budget bars stay (they show proportion, not amounts); KPI deltas hidden. Charts keep shapes, hide value labels and tooltips' amounts.
- *No budget / no payday* — streak card and next-due strip are hidden (A-75); the finish-setup card carries the payday step.
- *Streak 0* — card reads "A new run starts today" (neutral, no warning colour — BR-STK-02).
- *Streak off in Preferences* — card absent.
- *Nothing due in 7 days* — strip absent.
- *All setup steps done* — card replaced once by C-19 "Setup complete" and never shown again.
- *Goals flag off* — goal question never shown.

### S-12 Transaction detail — PLAN-AHEAD additions (D-102, D-104)
- **"Put towards a goal"** action in the overflow and as a row under Category when the transaction is a transfer or in the Savings bucket: opens a sheet listing active goals (same currency only) → assigns (FR-GOAL-02b). Assigned transactions show a goal chip; tap → S-48. Removing the chip un-assigns.
- **Fee line** (FR-FEE-08): when a fee was extracted, a row "Fee: 5.00 EGP · InstaPay transfer" under the amount, with "included in amount" or "charged separately" (BR-FEE-02). Overflow: **Mark as a fee / Not a fee** and fee type (FR-FEE-04).

## 2. Insights

### S-20 / S-24 — PLAN-AHEAD additions
- **S-20 Charts:** a **Fees radar** card after Top merchants (Free): this cycle's fee total and change vs last cycle → S-27. Hidden when no fee has ever been found. Under the chart list, a **Monthly recaps** row → list of the last 12 recaps → S-28.
- **S-24 Bills:** a **Days ahead** button in the header → S-26.

### S-26 Days ahead — الأيام الجاية (D-103)
**Purpose:** show, day by day, roughly how much money is left until payday, and which day is tightest. FR-FCST-01…06, BR-FCST-01…03. Mockup: canvas artboard 3.

```
┌──────────────────────────────┐
│ ← Days ahead      (7 days to payday) │
│ (EGP) (USD)                   │ C-09, only if > 1 currency
├──────────────────────────────┤
│ Expected money each day   (≈ estimate) │ C-38 forecast bars
│  ▇  ▆  ▅  ▁  ▇  ▆  ▆          │ today = primary; low day = apricot; others = light mint
│ 18 19 20 21 22 23 24          │ day number + weekday letter
│ ┌ Tightest day: Mon 21 · ≈ 96 EGP left ┐ │ warning strip (only when below threshold)
├──────────────────────────────┤
│ ~~~ "Monday has the valU instalment and the internet bill together…" │ C-14
├──────────────────────────────┤
│ Coming up             See all ▸│
│ 📺 Netflix      Sun 20   −200 │ C-36 rows
│ 💳 valU 5 of 12 Mon 21 −1,250 │
│ 📶 Internet     Mon 21  ≈ −420│ "≈" = estimated from last 3 bills
│ 📈 Certificate  Tue 22 +3,375 │ income in incomeText
├──────────────────────────────┤
│ Starts from your known balances (as of today 9:41). │ FR-FCST-05 line
│ هذه أرقام تقديرية وليست رصيدًا فعليًا.               │ FR-FCST-06 (standard Arabic)
└──────────────────────────────┘
```
**Components:** C-01, C-09, C-38, C-14, C-36, C-20.
**Interactions:** tap a bar → that day's items highlighted in the list and a tooltip "≈ left that day". Tap an item → its bill / instalment (S-24, S-25) or asset (S-44). See all → the list in full height. Overflow: **Warn me below** → amount field (default 0), **What is counted?** → sheet listing the inputs in plain words (BR-FCST-01/02).
**Validation:** threshold ≥ 0, same currency as the view.
**States**
- *Loading* — bar skeleton + 3 rows.
- *No dues and no payday* — C-28: "Tell me your payday and I'll show you the days ahead" → payday stepper.
- *Not enough history* (< 14 days) — bars shown from known dues only, banner "Gets sharper after two weeks" (A-75).
- *Balance unknown or stale* — the footer line reads "Starts from what's left in your budget" (FR-FCST-05).
- *All good* — no warning strip; mascot proud line or none.
- *Below threshold* — warning strip + calm mascot line (shocked pose, calm copy; never red).
- *Amounts hidden* (D-67) — bars stay, every amount `****`.
- *Card filter active* — figures for the selected accounts only; context line under the title.
- *Error* — C-29.

### S-27 Fees radar — رادار الرسوم (D-104)
**Purpose:** show what bank and wallet fees cost this cycle and the one habit that would cut them. FR-FEE-01…07, BR-FEE-01…03. Mockup: canvas artboard 4.

```
┌──────────────────────────────┐
│ ← Fees radar       (December ▾)│ period: cycle / month / custom (FR-FEE-07)
│ (All cards ▾) (EGP)(USD)      │ C-08, C-09
├──────────────────────────────┤
│ Fees you paid this cycle      │
│   286 EGP                     │
│ 34 EGP more than November · 27 transactions │
│ ▇▇▇▇▇▆▆▆▅▅▅▅▅▅▃▃              │ split bar by type (lightness differs; never colour alone)
├──────────────────────────────┤
│ ~~~ detective: "6 withdrawals from another bank's machine cost you 90…" │ C-14 (FR-FEE-03)
├──────────────────────────────┤
│ Where did they go?            │
│ ● Foreign-currency fees   3 txns        −110 ▸│
│ ● ATM at another bank     6 × 15 EGP     −90 ▸│
│ ● InstaPay fees           14 transfers   −46 ▸│
│ ● Wallet cash-out         4 times        −40 ▸│
├──────────────────────────────┤
│ Zaghlol reads fees from the same bank messages. Nothing leaves your phone. │
└──────────────────────────────┘
```
**Components:** C-01, C-08, C-09, C-11 (compact), C-14, C-16-style rows with colour dot, C-05.
**Interactions:** tap a type → S-11 filtered to those fee transactions. Long-press a transaction there → **Not a fee** (FR-FEE-04). Period chip → sheet (as S-20).
**Validation:** custom range start ≤ end.
**States:** *Loading* — skeleton. *Empty* — C-28 proud pose: "No fees this cycle. Nice." (no action). *First cycle* — comparison line hidden. *One type only* — split bar hidden. *Amounts hidden* (D-67) — amounts `****`, counts stay. *Error* — C-29.
**Rule shown in UI:** only fees stated in a message or marked by the user appear (FR-FEE-05); the "What is counted?" overflow item says so.

### S-28 Monthly recap — حصاد الشهر (D-106)
**Purpose:** a short, cheerful story of the finished cycle that the user can share. FR-RCP-01…06, FR-SHR-01…03. Mockup: canvas artboard 7.

```
┌──────────────────────────────┐
│ ▬▬ ▬▬ ── ── ──                │ C-40 story progress (card 2 of 5)
│ November recap · 2 of 5     × │
│                               │
│ You saved                     │
│   18%   of your income   🐦   │ one big figure per card
│ Your best month since we started. │
│ ┌ Most visited: Carrefour · 9 times ┐ │ supporting tiles (cards 2–4)
│ ┌ Quietest day: Tuesday · nothing spent ┐ │
│ ┌ Dining out: down 22% vs October ┐ │
│ ~~~ "A clean month. Shall we beat it next month?" │
│ [ Share this card ]           │ C-03 Gold-style apricot button
│ Amounts are hidden in the image. Only percentages show. │
└──────────────────────────────┘
```
Cards, in order (each skipped if its data is missing — FR-RCP-01): 1 opening (month name, days tracked) · 2 share of income saved · 3 most-visited merchant · 4 quietest weekday and biggest category change · 5 goals progress + "see you next month".
**Components:** C-40, C-14 (bubble only), C-03, C-34 via S-73.
**Interactions:** tap end side → next card; tap start side → previous (mirrors in RTL); swipe down or × → close; **Share** → S-73 with this card's template, amounts hidden by default. No auto-advance (Reduce Motion safe; nothing times out).
**Validation:** none.
**States:** *Hard month* (spent over income or over budget) — neutral copy set, no proud pose, no "best month" claims (FR-RCP-05). *Too little data* — no recap is created, so the screen is never reached (A-74). *Several currencies* — primary currency; a chip switches (FR-RCP-06). *Amounts hidden* (D-67) — amounts `****`, percentages shown. *Dark* — `surface` background with white text and apricot figure (no deep-green fill).
**Entry points:** "recap is ready" notification; one-time mascot banner on Home in the first 3 days of a new cycle; S-20 → Monthly recaps.

## 3. Money

### S-40 Money overview — PLAN-AHEAD addition (D-102)
A **Savings goals** block sits between the net-worth hero and "Cards & accounts": title «الحصّالة», total saved per currency / unit (one line each, never summed), the two goals closest to their date as compact C-37 rows, and **See all ▸** → S-47. With no goals: one row "Saving for something? Start a goal" → S-49. The **Add ▾** menu gains **Goal**.

### S-47 Savings goals — الحصّالة (D-102)
**Purpose:** see every goal, how much is saved, and whether each is on track. FR-GOAL-04/06/08. Mockup: canvas artboard 1.

```
┌──────────────────────────────┐
│ ← Savings goals            [+]│
├──────────────────────────────┤
│ Saved so far                  │ C-11 (one line per currency / unit)
│   41,500 EGP                  │
│ (Gold 21K · 5 g) (3,500 EGP every payday) │ chips: other units · total planned per cycle
├──────────────────────────────┤
│ ~~~ proud: "Right on track! Umrah closes in 3 paydays." │ C-14
├──────────────────────────────┤
│ ✈ Umrah            71%        │ C-37 goal card
│   32,000 of 45,000 EGP        │
│   ━━━━━━━━━━━━━━──            │
│   3 months left · 4,300 a month     (On track) │
│ 📱 New phone        32%        │
│   9,500 of 30,000 EGP         │
│   ━━━━━──────────  (apricot)  │
│   Add 600 a month to make your date (A bit behind) │
│ 🪙 Gold pound 👑    63%        │
│   5 of 8 g · 21K              │
│   The goal is in grams, not pounds  (On track) │
├──────────────────────────────┤
│ What you save is taken out of "safe to spend today" before you see it. │
└──────────────────────────────┘
```
**Components:** C-01, C-11, C-14, C-37, C-21 (Gold badge).
**Interactions:** tap a goal → S-48. + → S-49. Long-press a goal → reorder / archive. Overflow: **Archived goals**.
**Validation:** none.
**States:** *Loading* — skeleton cards. *Empty* — C-28 tour-guide pose: "What are you saving for?" + **New goal**. *Free user with a gold-gram goal after downgrade* — the goal stays readable; adding to it opens S-68 (BR-GOLD-04). *Goal reached* — card shows 100 %, proud confetti once (FR-GOAL-08), actions **Archive** / **Keep saving**. *Date passed* — status chip "Date passed" in neutral, action **Move the date** (EC). *Amounts hidden* (D-67) — amounts `****`, percentages and bars stay. *Error* — C-29.

### S-48 Goal detail — تفاصيل الهدف (D-102)
**Purpose:** add to or take from one goal and see its history. FR-GOAL-02…05/07.

```
┌──────────────────────────────┐
│ ← Umrah                    ✎  │
│        ( 71% ring )           │ C-37 large
│   32,000 of 45,000 EGP        │
│   13,000 to go · target 25 Feb│
│ ┌ Needed each payday  4,300 ┐ │ BR-GOAL-02
│ │ You planned         3,500 │ │ → "Add 800 to make your date" when behind
│ └───────────────────────────┘ │
│ Take it out of my daily limit  ⏻ │ FR-GOAL-05
│ [ Put money aside ]  ( Take out ) │
├──────────────────────────────┤
│ History                       │
│ 25 Nov  Put aside        +3,500 │ manual entry
│ 25 Oct  Transfer NBE → savings +3,500 ▸│ linked transaction → S-12
│ 02 Oct  Took out          −1,000 │
└──────────────────────────────┘
```
**Put money aside sheet (C-17):** amount (C-22, goal's currency fixed), date (≤ today), optional note; or **Pick a transaction** → recent transfers and Savings-bucket transactions in the same currency. Calm copy, no jokes on this sheet (money moment). Snackbar "Added to Umrah" + Undo.
**Gold-gram goal (Gold):** figures in grams; "Put aside" asks grams and which gold holding (S-44) it comes from; an "≈ EGP at today's price (date)" line under the ring (FR-GOAL-07).
**Interactions:** ✎ → S-49. History row with ▸ → S-12. Swipe a manual entry → delete (Undo).
**Validation:** amount > 0; take-out ≤ saved (BR-GOAL-04); date ≤ today; adding more than "to go" is allowed and marks the goal reached.
**States:** *No entries yet* — "Nothing here yet. Put aside your first amount." *Linked to an account* (FR-GOAL-03) — ring follows the account balance; manual add / take-out hidden; line "Follows NBE savings •7788". *Reached* — proud moment once. *Archived* — read-only with **Restore**. *Amounts hidden* (D-67) — amounts hidden. *Error* — C-29.

### S-49 Add / edit goal — هدف جديد (sheet) (D-102)
**Purpose:** create or change a goal in a few seconds. FR-GOAL-01, FR-ONB-14.

```
│ New goal                    × │
│ ( ✈ ) Name  [ Umrah        ]  │ icon picker + name
│ Target   ( Amount | Gold grams 👑 ) │ C-35
│ [ 45,000 ] EGP ▾               │ C-22  — or  [ 8 ] g · ( 24K | 21K | 18K )
│ By when?  [ Feb 2027 ]  (optional) │ month picker
│ Each payday  [ 3,500 ]  (optional) │ suggestion chip: "4,300 gets you there on time"
│ Take it out of my daily limit  ⏻ (on) │
│ [ Save ]                       │
```
**Interactions:** the suggestion chip fills the planned amount. Free user choosing **Gold grams** → S-68. Edit mode adds **Archive** and **Delete** (destructive dialog C-18: entries are removed, linked transactions are kept).
**Validation:** name 1–30 characters, unique among active goals; target > 0; date in the future; planned ≥ 0; Save disabled until valid. Changing the currency of a goal that has entries is blocked ("This goal already has savings in EGP").
**States:** *Prefilled* from the Home goal question (name + icon). *Unsaved changes* — N-03.

## 4. Ask Zaghlol

### S-50 Ask Zaghlol — PLAN-AHEAD additions (FR-CHAT-06)
New suggested chips and intents: "How much is left for Umrah?" (goal progress → compact C-37 inline), "How much did I pay in fees this month?" (→ figure per currency + **Open fees radar**), "Which day is tightest before payday?" (→ "≈" answer + **Open days ahead**). Answers follow hide-amounts mode: amounts hidden, with a "show" eye inside the bubble.

## 5. Settings

### S-70 / S-72 — PLAN-AHEAD additions
**S-70 Notifications** gains (FR-NTF-04):
```
│ Savings goals           ⏻               │ milestone reached · falling behind
│ Tight days ahead        ⏻  warn below [ 0 ] EGP │ FR-FCST-03
│ Monthly recap           ⏻               │
```
**S-72 Preferences** gains:
```
│ Show my streak on Home  ⏻ (on)          │ FR-HOME-07
```
**Validation:** warn-below ≥ 0. **S-60:** "Finish setup" row shows the same "3 of 5" progress as the Home card (FR-ONB-13).

## 6. Navigation

### 8. Additions — PLAN-AHEAD (2026-12-03)
```
     ├─ Tab 1 Home S-10
     │    ├─ next-due strip → S-26 Days ahead
     │    ├─ finish-setup card → the step's own screen
     │    └─ goal question → S-49 New goal (sheet)
     ├─ Tab 2 Insights
     │    ├─ Charts S-20 ─ Fees card → S-27 Fees radar ─ S-11 (filtered)
     │    │              └ Monthly recaps → S-28 Recap (overlay)
     │    └─ Bills S-24 ─ Days ahead → S-26
     ├─ Tab 4 Money S-40
     │    └─ Savings goals → S-47 ─ S-48 Goal detail ─ S-49 Edit (sheet)
Global overlays: + S-28 Monthly recap
```
The Insights tab keeps its three segments; forecast and fees are pushed screens, not new segments (keeps C-35 at ≤ 3).

| Rule | Behaviour |
|------|-----------|
| N-09 Recap overlay | S-28 covers the bottom bar; closing returns to where the user was. |

**Deep links added**
| Source | Opens | With |
|--------|-------|------|
| Goal milestone / falling behind (FR-NTF-04) | S-48 | that goal |
| Tight day ahead | S-26 | low day highlighted |
| Monthly recap ready | S-28 | first card |
| Upcoming due (existing) | S-24 | unchanged |
N-03 (unsaved changes) also covers S-49.

## 7. Components

### Additions — PLAN-AHEAD (2026-12-03)
| ID | Component | Anatomy | States / notes |
|----|-----------|---------|----------------|
| C-37 | **Goal card** | Icon tile · name (+ Gold badge) · "saved of target" · C-12-style bar · one support line · status chip. Large variant = ring instead of bar (S-48). | On track = `primary` bar + mint chip; behind = apricot bar + warning chip (`warning bg` / text); reached = full bar + proud moment; date passed = neutral chip. Never red. Compact row variant for S-40 and chat. |
| C-38 | **Forecast bars** | 7–35 day bars, day number + weekday letter under each; optional warning strip below. | Today = `primary`; low day = apricot `#FFA94D` **and** bold label (not colour alone); others = light mint `#8FD9B6` (dark: `brandMint` at 45 %). More than 14 days → horizontal scroll, today at the start edge. Mirrors in RTL (UX-D-01). Bars are fills only; all text meets 4.5:1. |
| C-39 | **Streak card** | Flame icon · "N days in a row" · personal best · 7 day dots with weekday letters. | Kept day = filled `primary` + check; today (open) = dashed ring; future = `surfaceAlt`. Missed day = empty neutral dot (no cross, no warning colour — BR-STK-02). Dark: fills `brandMint`, checks black. |
| C-40 | **Story viewer** | Progress segments (start edge first) · title + "n of m" · close (48 dp) · one big figure · up to 3 tiles · Zaghlol bubble · share button + privacy line. | Light: deep green `#0B5E43` ground, white text (7.8:1), apricot figure `#FFCB8E` (5.3:1, large text only), bubble on `zaghlol bg`. Dark: `surface` ground. No auto-advance. Tap zones ≥ 40 % width each side. |
| C-41 | **Setup checklist card** | Mascot (44 dp) · title · "n of m" · progress bar · rows: status mark + label + optional small button · dismiss ×. | Done rows muted with filled check; open rows with outline ring and a 36 dp-high button inside a 48 dp touch row. |

**Masked money:** the new screens follow the existing hide-amounts rule (D-67, FR-HOME-06): `****` with the currency kept; bars, rings and chart shapes stay; percentages stay.
**Fee type dots (S-27):** four chart fills chosen to differ in lightness (`#0B5E43`, `#34B27D`, `#FFA94D`, `#B8EED3`), always next to a text label.
**Validation catalogue adds:** goal name 1–30 unique; goal target > 0; goal date in the future; take-out ≤ saved; warn-below ≥ 0.

## 8. Journeys

### J-21 Start a savings goal — P-03 saver / P-01 salaried (PLAN-AHEAD)
Home goal question «بتحوّش لحاجة؟» → **Umrah** → S-49 prefilled: target 45,000, date, suggestion chip fills 4,300 per payday → Save → S-47 shows the goal; Home's safe-to-spend drops and its line reads "after bills and goals" (FR-GOAL-05). Next payday: a transfer to savings is captured → S-12 **Put towards a goal** → Umrah → progress updates; Zaghlol celebrates at 75 %.
**Proves:** FR-GOAL-01/02/04/05/08, FR-ONB-14, BR-GOAL-01…03.

### J-22 See a tight day coming — P-01 (PLAN-AHEAD)
Home next-due strip "valU instalment in 3 days" → S-26: Monday is the low day (≈ 96 left) because the instalment and the internet bill land together → user spends lightly for two days. If enabled, a "tight day ahead" notification arrives the evening before → S-26.
**Proves:** FR-FCST-01…06, FR-HOME-08, FR-NTF-04.

### J-23 Find out what fees cost — P-01 / P-06 foreign accounts (PLAN-AHEAD)
Insights → Charts → Fees radar card → S-27: 286 EGP this cycle, biggest part foreign-currency fees, tip about other-bank ATM withdrawals → tap ATM row → S-11 filtered → opens one → sees "Fee: 15 EGP · charged separately" on S-12.
**Proves:** FR-FEE-01…07, FR-FEE-08, BR-FEE.

### J-24 Monthly recap and share — any persona (PLAN-AHEAD)
New cycle starts → "Your November recap is ready" → S-28: five cards → **Share this card** on "saved 18 %" → S-73 with amounts hidden → share sheet.
**Proves:** FR-RCP-01…06, FR-SHR-02.

### J-25 Finish setup later — new user (PLAN-AHEAD)
Day 1: user skipped app lock and backup. Home shows "Finish setup · 3 of 5" → **Turn on** app lock (one tap + biometric) → 4 of 5 → a week later **Do it** opens S-66 for the free backup → card says "Setup complete" once and disappears.
**Proves:** FR-ONB-13, FR-ONB-04/10/11.

## 9. Mascot

### 3. Mascot moments added — PLAN-AHEAD
No new poses or Rive inputs: the new features reuse existing moments.
| Where | Pose / moment | Trigger |
|---|---|---|
| S-47 / S-48 goal milestone 25 / 50 / 75 % | proud | FR-GOAL-08, once per milestone |
| Goal reached | Saved! (proud hop + confetti) | 100 %, once per goal |
| Goal behind | tourGuide, gentle line | BR-GOAL-02 turns "behind"; at most once per cycle per goal |
| S-26 tight day | shocked pose with **calm** copy | FR-FCST-03 |
| S-27 fees tip | detective | FR-FEE-03 |
| S-28 recap | proud (good month) / tourGuide (hard month) | FR-RCP-05 |
| Home streak of 7, 14, 30 | proud, once each | BR-STK-01 |
| Broken streak | **none** | BR-STK-02 — no mascot reaction |
| Finish-setup card | tourGuide (small, static) | FR-ONB-13 |

## 10. Design decisions and assumptions
| ID | Decision | Why |
|---|---|---|
| UX-D-09 | Home shows at most two prompt-type cards at once, in a fixed order | The daily number must stay the first thing seen |
| UX-D-10 | Forecast and fees are pushed screens, not new Insights segments | Keeps the segmented control at three |
| UX-D-11 | Savings goals live in the Money tab, with a block on S-40 | Goals are money the user holds |
| UX-D-12 | A missed streak day has no cross, no warning colour and no mascot reaction | BR-STK-02 |
| UX-D-13 | The recap never auto-advances | Reduce Motion; no reading under time pressure |
| UX-D-14 | No new mascot poses | Existing moments cover every case |

| ID | Assumption |
|---|---|
| UX-A-08 | The recap uses a deep-green ground (`#0B5E43`, from the app icon) in light theme; dark uses `surface` |
| UX-A-09 | Recap entry on Home is a mascot banner for the first 3 days of a new month |
| UX-A-10 | Streak milestones celebrated at 7, 14 and 30 days |
| UX-A-11 | The "tight day" notification is sent the evening before, outside quiet hours |
| UX-A-12 | Goal icons come from a fixed set of about 12 |
| UX-A-13 | Dismissing the finish-setup card needs no confirmation; a snackbar offers Undo |

## 11. Pass against the app on `main` (2026-12-03) — overrides §1–§9 where they differ

The screen specs in `screens/*.md` have not followed the code since early November, so this pass was made against the code: `app/lib/features/home`, `insights/presentation/v2`, `accounts/presentation/money_tab.dart`, `recurring`, `notifications`, `settings`, `onboarding/application`, `ask`.

### 11.1 Home (S-10)
What Home is today, top to bottom: hero (primary currency only, D-86) → one card per other currency → scan banner → iOS setup nudge → **either** the mascot banner **or** the contextual cards (never both) → review pill → feed. The contextual block already holds: the payday-auto banner (D-81), **one** suggestion card chosen by the setup engine (payday → budget → backup, `onboarding/application/contextual.dart`), the app-lock offer, the finish-setup card and the account-review tip (D-99).

| Element | Change from §1 | Builds on |
|---|---|---|
| Finish-setup card | It exists as a one-line warning-coloured row («كمّل الإعداد · فاضل N خطوات») that opens Settings. D-107 turns it into C-41: neutral `surface`, small Captain Zaghlol, "n of m", the steps listed with a button on each open one. **Steps stay the ones the app tracks** — Android: bank messages, notifications, cards review, app lock; iPhone: Shortcuts, cards review, app lock. **Payday and backup are not steps**: payday is set automatically from the salary (D-81) and backup keeps its own suggestion card after 7 days (A-65). "n of m" counts every step of the platform, done or not; the card still shows only while a step is left. | `FinishSetupCard`, `setup_steps.dart`, `setup_progress` |
| Goal question | Becomes a fourth suggestion kind in the same engine, after backup: payday → budget → backup → **goal**. So it never appears beside another suggestion, and it is skipped while the mascot banner holds the slot. Same card shell as today's suggestion card, with choice chips instead of Yes / No. | `SetupSuggestionKind`, `SuggestionCard`, `setup_suggestions_handled` |
| UX-D-09 (two prompt cards at most) | Replaced by the rule the app already has: one suggestion at a time, plus the app-lock offer and the finish-setup card when they apply. | `HomeContextualCards` |
| Streak card, next-due strip | Placed after the review pill and before the feed. Both hidden in the empty state, while the first scan runs, and while a card filter is active (they describe the whole month, not one card). The strip reads the same dues as the Insights "Coming up" card. | `upcomingDuesProvider` |
| Hero line | The existing support line gains "after bills and goals" only when something is set aside (FR-GOAL-05). No other hero change. | hero in `home_screen.dart` |
| Eye button | Nothing new (D-67). The canvas artboard shows it as new and masks with dots; the app masks `****`. | `ZHideAmountsButton` |

### 11.2 Insights (S-20, S-24, S-26, S-27, S-28)
The Charts segment is the v2 layout (CHARTS-V2, T-209): **Overview / Categories / Trends**, with the 12 classic charts behind "All charts (12)". §2's entry points assumed the old chart list. Corrected:

| Element | Entry point now |
|---|---|
| S-26 Days ahead | A link row «الأيام الجاية» at the foot of the Overview **Coming up** card (which already lists the next three dues); the Bills segment header button; the Home next-due strip; the notification. |
| S-27 Fees radar | A v2 card on Overview, after Coming up: month's fee total + change → S-27. Hidden until a fee exists. It is **not** added to "All charts (12)". |
| S-28 recaps list | A row «حصاد الشهور» at the foot of the **Trends** tab, under the saved-per-month chart. |

- **Two estimates, one story.** The Overview hero already shows a spending *projection* for the month. S-26 shows *money left per day*. Both carry "≈", S-26's "What is counted?" sheet names the difference in one sentence, and S-26 reuses the hero's pace figure for everyday spending when the forecast has less than 3 months of history (replaces the wording of BR-FCST-02's fallback; the rule itself is settled in Phase 3).
- S-26 and S-27 use the shared period control and its names (D-82), and `V2Card` for their summary cards.
- S-28's title uses the same month name as the charts (D-82), e.g. a period starting 24 Nov is "December".

### 11.3 Money (S-40, S-47…S-49)
S-40 now has the net-worth breakdown (D-75), card types (D-73), bank badges (D-74) and the hidden-accounts row. The goals block sits between the net-worth hero and "Cards & accounts", unchanged from §3. Goals never count a hidden account's linked balance (D-101: hidden = not counted). A goal linked to an account (FR-GOAL-03) must be in that account's currency (D-98).

### 11.4 Settings, notifications, Ask
- **Notifications (S-70):** three new entries in the existing type list (`NotificationType`): savings goals, tight days ahead, monthly recap. The weekly summary stays as it is; the monthly recap notification is separate and goes out once, on the first morning of the new month's period.
- **Preferences (S-72):** only "Show my streak on Home". Hide amounts already lives there.
- **Ask (S-50):** the three new intents are added to the local grammar (`ask_grammar.dart`) and answered on the phone. They are tried before the online helper, like every local intent (FR-LLM-01), and add no data to what the helper may send.

### 11.5 Copy
`plan-ahead-copy.md` uses draft keys. When merged into `copy-deck.md` they take that file's naming (§0.1: `home_prompt_*`, `home_*`, `insights_*`, `money_goals_*`, `notifications_settings_*`, `mascot_*`) and plural forms (§0.4). Reused as they are: `home_prompt_finishSetup`, `commonAmountsHide` / `commonAmountsShow`. Replaced: `home_prompt_finishSetupSteps` (steps left) by a "{done} of {total}" line. English "cycle" in the draft becomes "month" where users see it (D-84 for Arabic; same in English for consistency).

### 11.6 Mockups
The canvas was drawn before this pass. Known differences from this spec: Home shows the eye as new and dot masks; the finish-setup card lists payday ("budget ready") and backup as steps; Home shows the setup card and the goal question together; the forecast and fees screens show no period control. They need redrawing with the app's real Home and Insights v2 before the UI tasks start, plus dark and English variants. **Redrawn by T-402:** `mockups/plan-ahead/` (index in its `README.md`) shows the eye as existing with `****` masks, the app's own setup steps, the goal question as the only prompt, and the period control on S-26 and S-27, in Arabic light, True Black and English light for Home, S-26 and S-47.

### 11.7 For the PO
1. Finish-setup steps: keep the app's own steps; payday and backup are not steps (changes A-78).
2. The goal question waits its turn behind the payday, budget and backup suggestions.
3. Entry points in §11.2.
