# Charts plus: compare, category page, ask from a chart, better empty state — SRS addendum (CHARTS-PLUS)

| | |
|---|---|
| Document | `docs/01-requirements/charts-plus.md` (addendum to `requirements.md`; sibling of `plan-ahead.md`, `ask-llm.md`) |
| Version | 1.0 — **approved by the PO 2026-12-06 01:58 (Cairo)** with the recommended answer to every open question (OQ-22…OQ-27, see "PO answers" below) |
| Date | 2026-12-06 |
| Milestone | M11 |
| Source | PO, 2026-12-05/06 (Cairo), on the charts mockups: "implement that: Ask from a chart, compare (2), the category page (5)". Mockups: `docs/02-design/mockups/charts-plus/source/ChartDetail.dc.html`, `CategoryPage.dc.html`, `ChartAsk.dc.html` |
| Decisions | **D-110** compare on a chart · **D-111** category page · **D-112** ask from a chart · **D-113** better empty state (*PO to confirm scope, OQ-25*) · **D-114** mockup items not chosen |
| Design | to follow (Phase 2): `docs/02-design/charts-plus-ux.md` and copy |

IDs used here: **FR-CHT-09…FR-CHT-24**, **FR-CHAT-07…FR-CHAT-11**, **BR-CHT-01…BR-CHT-14** (new series; the SRS has no BR-CHT rows), **A-79…A-88**, **EC-83…EC-97**, **OOS-25…OOS-30**, **OQ-22…OQ-27**. Highest used before: FR-CHT-08 (SRS §7.13), FR-CHAT-06 (`plan-ahead.md`), A-78, EC-82, OOS-24 (`plan-ahead.md`), OQ-21 (SRS §15). Priority: MoSCoW. Tier: F = Free, G = Gold.

"Month" means the budget month («شهر»): payday to the day before the next payday, named by D-82 (a month that starts after day 20 carries the next month's name). Arabic never says «دورة» (D-84). Charts may also show calendar months or other ranges (D-68); rules below say which.


## PO answers (2026-12-06 01:58 Cairo) — these settle the open questions

| OQ | Answer |
|---|---|
| OQ-22 | Compare ships first on **Categories «راحت فين», Top places, Cards & wallets**. |
| OQ-23 | "Same month last year" is **hidden** when there is no data that far back. |
| OQ-24 | The category page **opens first**; its button opens the transactions (today's drill). |
| OQ-25 | The better empty state (D-113) is **in scope**. |
| OQ-26 | Everything in CHARTS-PLUS is **Free**. |
| OQ-27 | **Build** the three new on-phone answers (`paceDrivers`, `monthEndLeft`, `topSpendDay`) with their grammar changes. |

Where the text below still says "PO to confirm" or "recommended", read it as decided as above.

## Changes from Phase 3 (accepted by the PO 2026-12-06 02:39)

The FR rows below are **not rewritten**; where a row and this list differ, this list wins. Full text and reasons: `docs/03-technical/charts-plus.md` §9 #1–#8.
1. No card filter on compare or on S-29 (FR-CHT-09 and FR-CHT-14 mention one; Charts have none as built).
2. FR-CHT-19 needs a drill change: chart drills list only the rows the chart counts.
3. BR-CHT-11: chips carry a resolved chart period, not an Ask period.
4. `topSpendDay` copy says «وأكبر جزء منه على» ("the biggest share on"), not «وأغلبه على».
5. "On pace" band is ±3 % for `paceDrivers` and the pace chip label.
6. A-82 base = max(this total, compared total); changes of 1,000 % or more show as "new".
7. EC-90 is covered for "previous" only.
8. Inside a category the drill header uses the donut's value, so header = slice = places.

## 0. What already exists — read first

The app is almost fully built. This addendum asks only for what is new. Checked against `main` on 2026-12-06.

### 0.1 Compare on a chart (D-110)

| Reused as is | Where |
|---|---|
| Chart period: presets, stepping, remembered choice (D-68, FR-CHT-04) | `chart_period_selection.dart`, `chart_period_bar.dart` |
| "Previous period of the same kind", cut to the same elapsed days while the period is open (`ResolvedChartPeriod.previous`, `previousFull`) | `chart_period_selection.dart` `resolveAll` |
| Change in basis points, exact integer maths (`deltaBp`, `mulDivRound`) | `chart_rules.dart` |
| Per-category spend of any period, with all counting rules (hidden accounts, internal transfers, refunds, reimbursements, cash cover) | `ChartRepository._byCategory`, `categoryDonut` |
| Mean of up to 3 earlier complete budget months, cut to the same elapsed days, per category (`monthVsAverage`; needs at least 2 complete months) | `chart_repository.dart` §7, chart "This month vs your 3-month average" |
| Category rows with a grey tick at last period's same-days amount and a change chip | `v2/category_rows.dart` (`CategoryBarRow`) |
| Hero pace chart: last period as a dashed line; scrub tooltip with this period and last period at that day | `v2/pace_chart.dart` |
| Drill header with total, count and change vs the previous period | `charts/chart_drill.dart` |
| "Explain" (اشرحلي) on the chart detail | `chart_detail.dart` `_Explainer` |

| New |
|---|
| A "compare with" control on the chart detail (S-21) with three bases: last month, 3-month average, same month last year. |
| "Same month last year" periods (none exist today). |
| The 3-month average for charts other than "vs average", and for calendar-month periods. |
| Ghost (dashed outline) bars beside this period's bars on the chart detail. Today the category detail is a donut plus rows. |
| A tap tooltip with this value, the compared value and the % change. |
| A Captain Zaghlol line naming what changed most, with one next-step button. |

### 0.2 Category page (D-111)

| Reused as is | Where |
|---|---|
| Net spend and count of one category in one period | `ChartRepository.scopedSpend` (drill header) |
| Share of spend (`shareBp`) | `categoryDonut` |
| Six-bucket trend of one category (budget months for a budget-month period, else calendar months), open bucket marked | `v2/categories_providers.dart` `categoryTrendProvider`, `savedBuckets` |
| Category budgets per currency (`period = 'cycle'`) | `ChartRepository.categoryBudgets`; Budget screen S-22 |
| Merchant ranking (net spend, NULL-norm fallback) — today only for all spend | `ChartRepository._rankedMerchants` |
| "Open transactions" for a category, filtered list in its own scope | `openChartDrill` |
| Essential categories (needs/obligations buckets) never targeted by tips | `essentialCategoryIdsProvider` |
| Categories tab: ranked rows, selected row's Zaghlol line and six-period trend | `v2/categories_tab.dart` |

| New |
|---|
| One page per category, opened from a slice or a category row. |
| Three figures: this period, left of its budget, average transaction. |
| A budget line on the six-period bars. |
| "Where it goes": top places **inside** the category. |
| One tip that uses the category's own data, including one new template (biggest place). |
| A button to all its transactions, with their count. |

### 0.3 Ask from a chart (D-112)

| Reused as is | Where |
|---|---|
| Ask Zaghlol on the Zaghlol tab; suggestion chips (`AskChip`) show their label as the user's bubble | `features/ask`, `ask_chat_controller.dart` `sendChip` |
| **Chips always run on the phone**, even when the online helper is on; only typed text goes to the flow that may call `LlmAskFlow` after consent | `ask_chat_controller.dart` `_answer` |
| Local plan executor for catalogue plans (`runLocalPlan`, no request, no quota) | `ask_chat_controller.dart`, `ask-llm.md` §3 |
| Local intents: `spend, comparePeriods, topMerchants, accountBalance, budgetRemaining, upcomingDues, biggestExpense, savings, roast, exchange, goalLeft, feesPaid, tightestDay` | `packages/zaghlol_parsing/lib/chat/ask_types.dart`, `ask_grammar.dart` |
| Forecast (D-103) and its local switch, read by Ask (`tightestDay`) | `features/forecast`, `askForecastEnabledProvider` |
| Daily net spend of a period | `ChartRepository.dailySpend` |

The three mocked questions, checked against the local engine today:

| Mocked chip | Answered locally today? | Typed today, it would… | This addendum |
|---|---|---|---|
| «ليه ماشي أسرع الشهر ده؟» "Why am I going faster this month?" | **No.** No intent explains pace. | score no intent → online helper (if on and consented) or fallback | New local intent `paceDrivers` (FR-CHAT-08) |
| «هيفضل معايا كام آخر الشهر؟» "How much will I have left at month end?" | **No.** `tightestDay` gives the lowest day, not the last day. | match `accountBalance` («معايا كام», weight 95): a wrong answer | New local intent `monthEndLeft` (FR-CHAT-09) |
| «إيه أكتر يوم صرفت فيه؟» "Which day did I spend most?" | **No.** No intent ranks days. | match `spend` with a "day" period: a wrong answer | New local intent `topSpendDay` (FR-CHAT-10) |

Chips for other charts use intents that exist today (`comparePeriods`, `topMerchants`, `biggestExpense`, `savings`, `budgetRemaining`), with the chart's period, currency and category passed in (FR-CHAT-07). **No chart chip ever goes to the online helper.**

| New |
|---|
| A chip row under a chart on its detail page. |
| Chips that carry slots (period, currency, category). Today a chip carries only an optional goal id. |
| Three local intents and their answer templates. |
| Grammar cues so the same questions typed are also answered locally (S). |

### 0.4 Better empty state (D-113)

| Reused as is | Where |
|---|---|
| Each chart's minimum-data rule returns `ChartNotEnoughData(reason, have, need)` | `chart_models.dart` `ChartThresholds`: day/hour 10 transactions, vs average 2 complete months, net worth 2 snapshots, inflation 3 merchants |
| A Zaghlol line that says what is missing ("I need 2 more months") | `charts/chart_thin.dart` (`insightsThin*`), `chart_card.dart` (`ChartThinState`); ARB `insightsChartsEmptyFilter`, `insightsChartsEmptyCycle`, `insightsChartDetailNeedsData` |

| New |
|---|
| A faint preview shape of the chart (not the user's data). |
| A progress bar "have of need" in the chart's own unit. |

## 1. Decisions

| ID | Decision |
|---|---|
| D-110 | **Compare on a chart.** On a chart's detail page the user picks "compare with": last month, 3-month average or same month last year. The compared period is drawn as ghost (dashed outline) bars beside this period's bars. Tapping a bar shows this value, the compared value and the % change. A Captain Zaghlol line names what changed most and offers one next step. Charts in v1: OQ-22. |
| D-111 | **Category page.** Tapping a category (a slice or a category row) opens one page for it: this period, left of its budget, average transaction; six periods of spend against the category's budget line; where the money goes (top places); one Zaghlol tip; a button to all its transactions. How it relates to today's drill: OQ-24. |
| D-112 | **Ask from a chart.** Under a chart, 2–3 ready question chips about that chart. Tapping one opens Ask Zaghlol with that question asked and answered. Every chip is answered by a local intent on the phone; none goes to the online helper. Three new local intents are needed for the pace chart (OQ-27). |
| D-113 | **Better empty state** *(PO to confirm it is in scope, OQ-25; recommended: in)*. A chart without enough data shows a faint preview shape, one line saying what unlocks it, and a progress bar in the chart's own unit. |
| D-114 | **Not chosen from the mockups:** "pin to Home" and "share" on the chart detail (OOS-25, OOS-26). "Explain" already exists and stays. |

## 2. Entitlements (adds to SRS §5.2)

| Capability | Free | Gold |
|---|---|---|
| Compare, category page, ask from a chart, empty state | ✔ (A-79, OQ-26) | ✔ |

All charts are open to Free today (CHARTS-FREE, FR-CHT-02). If `GoldGate.chartsOpenToFree` is turned off, a locked chart shows its locked card and none of these features.

## 3. Functional requirements

### Compare on a chart — D-110
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-CHT-09 | **Compare control** on the detail page (S-21) of the charts chosen in OQ-22 (recommended: Categories «راحت فين», Top merchants, Cards & wallets). Options: last month, 3-month average, same month last year (BR-CHT-01). An option with no data behind it is hidden (BR-CHT-02, OQ-23). Default and memory: A-80. | M | F | The control follows the chart's period, currency and card filter. It never changes the chart period itself. |
| FR-CHT-10 | **Ghost bars.** Each item (category, place or card) shows this period's bar and, beside it, the compared value as a dashed outline bar. A legend names both, using the period names of the screen (e.g. «ديسمبر» / «نوفمبر»), not fixed words. Items are ranked by this period's amount; an item present only in the compared period shows only its ghost bar. Top N + "Other" as today (FR-CHT-07). | M | F | RTL: items run right to left; LTR mirrored. Ghost bars stay visible in True Black (D-79). Spending is never red. |
| FR-CHT-11 | **Tooltip.** Tapping an item (or its bar) shows: item name and this value; the compared value with its label; the change in % with a word for direction («زادت» / «قلّت»). Tap elsewhere or another item closes or moves it. | M | F | With hide amounts on (D-67) both values show `**** ج.م`; the % stays. Screen readers get the same text. Target ≥ 48 dp. |
| FR-CHT-12 | **Zaghlol line.** Under the chart, one Captain Zaghlol line names the item that changed most (BR-CHT-05) and says how the rest moved, plus one next-step button: Categories → that category's page (FR-CHT-14); Top merchants → that place's transactions (existing drill); Cards → that card's detail (FR-CARD-02). | M | F | Text from templates with real values (FR-CHT-03 style). Never shaming (FR-L10N-04). With nothing that changed enough, the line says so and shows no button. |
| FR-CHT-13 | The compare figures follow every counting rule of the chart they sit on: one currency, hidden («مش بتاعي») accounts and internal transfers excluded, refunds and reimbursements netted, cash cover applied. | M | F | For any item, the "this period" value equals what the chart shows without compare. |

### Category page — D-111
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-CHT-14 | **Entry.** Tapping a category slice (donut, share strip) or a category row (Overview "where it went", Categories tab, chart detail rows, the compare next-step button) opens the category page for that category, period, currency and card filter. "Other" (folded slices) does not open a page. Relation to today's direct drill: OQ-24. | M | F | Back returns to where the user came from, with the same scroll and selection. |
| FR-CHT-15 | **Header and three figures.** Title = category name; subtitle = period name and share of spend («ديسمبر ٢٠٢٦ · ٣١٪ من صرفك»). Figures: (1) this period's net spend; (2) left of its budget (BR-CHT-07), or "no budget yet" with a link to set one (Budget editor); (3) average transaction (BR-CHT-06). | M | F | Every amount shows its currency. Hide amounts masks all three (D-67). |
| FR-CHT-16 | **Six periods against the budget line.** Six bars of this category's spend ending at the chosen period (budget months for a budget-month period, else calendar months — same buckets as today's trend), the open one marked, and a dashed line at the category's budget (BR-CHT-08). | M | F | No budget → no line. Bars named per D-82 in budget-month mode. |
| FR-CHT-17 | **Where it goes.** Up to 5 places (merchants) inside this category, each with amount and a bar scaled to the biggest; the rest as "Other" (BR-CHT-09). Tapping a place opens its transactions in this category and period. | M | F | Place amounts plus "Other" add up to the figure in FR-CHT-15 (1). |
| FR-CHT-18 | **One tip.** One Captain Zaghlol line from templates with the user's own values (BR-CHT-10). | S | F | Never a cut tip for an essential category (needs/obligations buckets). Copy review (FR-L10N-04). |
| FR-CHT-19 | **All transactions.** A button «شوف كل عمليات <category> (<count>)» opens the existing filtered list for this category, period and currency. | M | F | The count equals the rows the list shows. |
| FR-CHT-20 | **Other currencies.** If the category also has spend in another currency in the period, one line per currency («كمان ٤٠ دولار في نفس الفئة») opens the same page in that currency. | S | F | Never summed with the page's currency (BR-FX-02). |

### Ask from a chart — D-112
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-CHT-21 | **Chip row.** Under the chart on its detail page, a label «اسأل زغلول عن الرسمة دي» and 2–3 chips from the fixed table in A-84. A chip whose intent cannot answer for the current period is not shown (BR-CHT-12). | S | F | Chips wrap; each ≥ 44 dp high; RTL and LTR. |
| FR-CHAT-07 | **Chart chips run locally with the chart's slots.** Tapping a chip opens Ask Zaghlol, shows the chip text as the user's bubble, and answers it with its bound local intent and the chart's period, currency and category (BR-CHT-11). Nothing is sent; no online-helper quota is used. | M | F | Network capture test: tapping every chart chip with the online helper on and consented makes no request. |
| FR-CHAT-08 | **New local intent `paceDrivers`** («ليه ماشي أسرع الشهر ده؟»): how far spend to date is above or below the budget's even pace (BR-BUD-04), and the 1–2 categories whose spend rose most against last month's same days. | M | F | Without a budget: compares with last month's same days only. When spend is not faster, the answer says so; it never invents a reason. Per currency. |
| FR-CHAT-09 | **New local intent `monthEndLeft`** («هيفضل معايا كام آخر الشهر؟»): the forecast's estimate (BR-FCST-01) for the last day before the next payday, per currency, marked "≈", with the starting point the forecast used (FR-FCST-05). | M | F | Hidden as a chip while the forecast switch is off. Payday not set → end of calendar month (EC-78). |
| FR-CHAT-10 | **New local intent `topSpendDay`** («إيه أكتر يوم صرفت فيه؟»): the day with the highest net spend in the period, its amount and its biggest category, per currency. | M | F | Same counting as the charts (FR-CHT-13). Ties: the later day. |
| FR-CHAT-11 | The same three questions, typed in Egyptian Arabic, MSA or English, are understood by the local grammar and answered locally (not by `accountBalance` or `spend`). | S | F | «هيفضل معايا كام آخر الشهر؟» → `monthEndLeft`, not `accountBalance`; «إيه أكتر يوم صرفت فيه؟» → `topSpendDay`, not `spend`; «ليه ماشي أسرع؟» → `paceDrivers`. |

### Better empty state — D-113 (scope: OQ-25)
| ID | Requirement | Pri | Tier | Acceptance criteria |
|----|-------------|-----|------|---------------------|
| FR-CHT-22 | **Preview shape.** Wherever a chart shows its not-enough-data state today (S-20 list, S-21 detail, Insights v2 cards), it shows a faint, fixed preview of the chart's shape (not the user's data) behind the existing Zaghlol line. | S | F | The preview is decorative: hidden from screen readers; reduced in True Black like other fills. |
| FR-CHT-23 | **Progress.** When the reason has a count (too few transactions, months, snapshots, places), a bar shows `have` of `need` in that unit with "N left" («١ من ٢ شهر · فاضل شهر»). | S | F | No bar for "no data at all" or "no income". The numbers come from the chart's own rule (`ChartThresholds`), never a fixed "30 days". |
| FR-CHT-24 | The line says what unlocks the chart in the user's terms (existing `insightsThin*` lines; new copy only where a reason has none). | S | F | Copy in Egyptian colloquial, «شهر» not «دورة». |

## 4. Business rules

### Compare
- **BR-CHT-01 Compared periods.** For the chosen period P:
  - *Last month* = `ResolvedChartPeriod.previous` (the period one step back; cut to the same elapsed days while P is open).
  - *3-month average* = for each item, the mean of the 3 periods of the same kind before P (budget months for a budget-month P, calendar months for a calendar-month P), each cut to P's elapsed days while P is open, as `monthVsAverage` does today. Only complete periods count (the user's first data day is on or before the period's start). 2 complete periods are enough; the label then says "average of 2 months". Offered only for budget-month and calendar-month periods.
  - *Same month last year* = for a budget month, the budget month with the same D-82 name one year earlier, using that time's payday schedule; for a calendar month, the same month one year earlier; for any other range, the same dates one year earlier (29 Feb → 28 Feb). Cut to P's elapsed days while P is open.
- **BR-CHT-02 Availability.** An option is shown only when its period(s) have data: *last month* when it has any counted transaction in the currency; *3-month average* when at least 2 complete earlier periods exist (`averageMinCycles`); *same month last year* when the user's data starts on or before that period's first day (OQ-23).
- **BR-CHT-03 Mean.** Mean = sum of the item's net spend over the counted periods ÷ their number, rounded half away from zero to the currency's minor unit (`mulDivRound`). Integer minor units only.
- **BR-CHT-04 Change.** Change % = (this − compared) ÷ compared, in basis points (`deltaBp`), shown rounded per the existing percent format. Compared = 0 and this > 0 → "new", no %. This = 0 and compared > 0 → "none this month", −100 %.
- **BR-CHT-05 What changed most.** The item with the largest absolute change in minor units; ties by larger this-period amount, then name. If no item changed by at least 10 % **and** at least 1 % of this period's total (A-82), the line says spending is close to the compared period and shows no button.

### Category page
- **BR-CHT-06 Average transaction** = the category's net spend in the period ÷ the number of its spend rows (the same count as the drill header), rounded half away from zero to the minor unit. Hidden when the count is 0.
- **BR-CHT-07 Left of budget** = the same figure the Budget screen (S-22) shows for this category and budget month, rollover included when on. Shown only when the chosen period is one budget month and the category has a budget in the page's currency. It may be negative ("over by …"). For other periods the tile shows the transaction count instead.
- **BR-CHT-08 Budget line** = the category's current budget in the page's currency (A-81). Drawn only in budget-month mode.
- **BR-CHT-09 Places in a category** use the merchant ranking of the Top merchants chart, limited to the category's rows. Rows with no merchant are grouped as "No place name" («من غير اسم مكان»). Free and Gold both see 5 (A-83).
- **BR-CHT-10 Tip.** One line, first template that applies: (1) biggest place share: "<place> alone is <amount>, <share> of <category>" when one place is ≥ 33 % of the category; (2) for a non-essential category, a saving estimate "two fewer a week saves ≈ <s> a month", s = average transaction at that place × 2 × 4 (A-85), only if that place had ≥ 8 transactions in the period; (3) the change vs last month (FR-CHT-08 wording); (4) otherwise the existing category tip. Estimates carry "≈".

### Ask from a chart
- **BR-CHT-11 Chip binding.** Each chip is bound to one local intent and its slots: period = the chart's period (as an `AskPeriod`: the budget month with its offset, a calendar month, or the range), currency = the chart's currency, category = the page's category (category page only, if chips are later added there). Its text is the label only; the answer never comes from parsing the label.
- **BR-CHT-12 Period scope.** `paceDrivers` and `monthEndLeft` answer only about the current budget month; their chips are hidden for any other period. `topSpendDay`, `comparePeriods`, `topMerchants`, `biggestExpense` and `savings` follow the chart's period.
- **BR-CHT-13 Answers** follow FR-CHAT-01/03: one figure per currency, primary currency first; "no data" answers for empty periods (EC-33); never a made-up number; hide amounts applies (D-67).

### Empty state
- **BR-CHT-14 Progress unit** = the reason's unit: transactions (day/hour pattern), complete months (vs average, compare average), snapshots shown as months (net worth, one snapshot per month, A-20), places (inflation). Progress = min(have, need) ÷ need.

## 5. Edge cases
- EC-83 Compared value is 0 for an item that has spend now → tooltip says "new", no % (BR-CHT-04).
- EC-84 Item spent in the compared period only → ghost bar alone; tooltip says "none this month".
- EC-85 Period still open on day 1 → compared periods are cut to 1 day; the line avoids "changed most" when totals are tiny (BR-CHT-05).
- EC-86 Payday changed between the two periods → each period keeps its own start and end from the payday schedule; lengths may differ; to-date cut uses elapsed days.
- EC-87 Only 1 complete earlier month → "3-month average" hidden; 2 → shown as "average of 2 months".
- EC-88 Account later marked «مش بتاعي» → its transactions leave both the current and the compared figures (D-100 (2), D-101 (1)).
- EC-89 Transaction re-categorised or deleted → all figures, ghost bars and the category page recompute; no stored snapshot.
- EC-90 Currency used only in the compared period → that currency's chart shows ghost bars only; nothing is converted.
- EC-91 Hide amounts on → tooltips, figures, place amounts, the budget label and chip answers mask amounts; % and counts stay.
- EC-92 Uncategorised spend → its page shows figures, places and transactions; no budget tile; tip suggests categorising.
- EC-93 Subcategory (Gold custom) → the page is for the tapped id only, as its slice is today; no roll-up (OOS-29).
- EC-94 Cash category (`sys:cash`) → figures follow the cash-cover rule of the donut; "where it goes" shows the existing cash note instead of places.
- EC-95 Category budget set in another currency → no budget tile or line in this currency's page.
- EC-96 Forecast switch off, or no budget and no payday → `paceDrivers` uses last month only; `monthEndLeft` chip hidden.
- EC-97 Chart has some data but below the minimum (e.g. 6 of 10 transactions) → preview + line + "6 of 10" bar; at 10 the real chart shows.

## 6. Out of scope (adds to SRS §12)
| ID | Item | Reason |
|----|------|--------|
| OOS-25 | "Pin to Home" (ثبّت في الرئيسية) on a chart | D-114, not chosen by the PO |
| OOS-26 | "Share" a chart from its detail page | D-114, not chosen (share studio stays for recap and share cards) |
| OOS-27 | Comparing with a custom period the user picks | Not in the mock; later option |
| OOS-28 | Budget history (budget line as it was in each past month) | No budget history is stored; A-81 |
| OOS-29 | Rolling subcategories into their parent on the category page | Charts count each category id on its own today |
| OOS-30 | Chart chips on Home and on Insights v2 cards; chips on the category page | Not mocked; later option. Chips only on chart detail pages in v1 |

## 7. Assumptions
| ID | Assumption |
|----|------------|
| A-79 | All CHARTS-PLUS features are Free, like all charts today (CHARTS-FREE) and Ask (A-07). `paceDrivers` overlaps the Gold "deep" chart coaching (drivers); accepted because Ask is Free (OQ-26). |
| A-80 | Compare starts on "last month". The user's last choice is remembered across launches, one setting for all charts, like the chart period. |
| A-81 | The budget line and "left of budget" use the category's budget as it is today; there is no budget history (OOS-28). |
| A-82 | "Changed enough" threshold for the Zaghlol line: 10 % and 1 % of the total (BR-CHT-05). Tunable in Phase 3. |
| A-83 | "Where it goes" shows 5 places for everyone (the Free top-5 limit of FR-CHT-02 already matches). |
| A-84 | Chips per chart in v1 (labels from the copy deck): **Burn rate / pace** — `paceDrivers`, `monthEndLeft`, `topSpendDay`. **Categories** — `topMerchants`, `comparePeriods`, `biggestExpense`. **Top merchants** — `biggestExpense`, `comparePeriods`, `topSpendDay`. **Cash flow** — `savings`, `comparePeriods`, `monthEndLeft`. Other charts: no chips in v1. |
| A-85 | The tip's saving estimate uses "two fewer a week" and 4 weeks a month; always "≈"; flagged for copy and domain review (Section 9). |
| A-86 | The category page follows the chart period; from the Overview card it opens on the period the Overview shows. |
| A-87 | No new remote flag. The architect may add a local switch like ADR-028. |
| A-88 | The preview shapes are fixed drawings per chart type, owned by design. |

## 8. Acceptance notes (synthetic data)

Ahmed: EGP primary, payday 25, NBE debit and CIB credit, a Wise USD account. "December" budget month = 25 Nov – 24 Dec 2026 (D-82). "November" = 25 Oct – 24 Nov 2026. Today is 6 Dec 2026 (day 12 of December).

| Req | Given / When / Then |
|---|---|
| FR-CHT-09/10/11 | **Given** the Categories chart on "November" (closed), Bills EGP 1,200.00 and last month ("October", 25 Sep – 24 Oct) Bills EGP 915.00, **when** Ahmed picks "last month" and taps Bills, **then** the tooltip reads «فواتير · ١٬٢٠٠ ج.م» / «أكتوبر ٩١٥ ج.م · زادت ٣١٪» (deltaBp 3,115). Arabic-Indic digits when that setting is on. |
| BR-CHT-01 (open) | **Given** "December" on 6 Dec (12 days), **when** "last month" is picked, **then** the compared period is 25 Oct – 5 Nov, not the whole of November. |
| BR-CHT-01 (average) | **Given** Bills in the "August" / "September" / "October" budget months (25 Jul – 24 Oct) EGP 900.00 / 1,000.00 / 1,100.00 and November EGP 1,200.00, **when** "3-month average" is picked, **then** the ghost bar is EGP 1,000.00 and the change +20 %. **Given** data starts 20 Aug (so "August", 25 Jul – 24 Aug, is not complete), **then** only September and October count and the label says "average of 2 months" (mean EGP 1,050.00, +14 %). |
| BR-CHT-02 / OQ-23 | **Given** Ahmed's first transaction is on 1 Mar 2026, **then** "same month last year" is hidden for November 2026. |
| FR-CHT-12 | **Given** Bills +285.00 is the largest change and the rest moved less, **then** the line reads like «الفواتير هي اللي فرقت الشهر ده، زادت ٢٨٥ ج.م. الباقي قريب من الشهر اللي فات.» and the button «شوف فواتير نوفمبر» opens the Bills page for November. |
| FR-CHT-13 / EC-88 | **Given** a Talabat EGP 300.00 expense on an account later marked «مش بتاعي», **then** neither November nor October figures include it, on the chart or the ghost bars. |
| EC-90 | **Given** Ahmed spent USD 40.00 on Dining in October only, **then** the USD chart shows a Dining ghost bar of USD 40.00 and no current bar; the EGP chart is unchanged. |
| FR-CHT-15/16 | **Given** Dining in "November": EGP 2,070.00 in 24 transactions, a Dining budget of EGP 2,500.00, **then** the page shows EGP 2,070.00, left EGP 430.00, average EGP 86.25 (2,070.00 ÷ 24), «٣١٪ من صرفك», and six bars Jun…Nov with a dashed line at 2,500.00. |
| FR-CHT-17 | **Given** Dining places: Talabat EGP 760.00 (16), Cilantro EGP 370.00 (6), others EGP 940.00 (2), **then** rows show Talabat, Cilantro and the rest, adding to EGP 2,070.00. |
| BR-CHT-10 | **Then** the tip reads like «طلبات لوحدها ٧٦٠ ج.م، أكتر من تلت الأكل بره. لو قلّلت طلبين في الأسبوع توفّر حوالي ٣٨٠ ج.م في الشهر.» (47.50 × 2 × 4). **Given** the category is Rent (obligations), **then** no saving line. |
| FR-CHT-19 | **Then** «شوف كل عمليات الأكل بره (٢٤)» opens the list filtered to Dining, 25 Oct – 24 Nov, EGP, expenses; it shows 24 rows. |
| D-67 | **Given** hide amounts on, **then** the three figures read `**** ج.م`, the tooltip `**** ج.م · زادت ٣١٪`, and screen readers say "amount hidden". |
| FR-CHAT-07 | **Given** the online helper is on and consented, **when** Ahmed taps «إيه أكتر يوم صرفت فيه؟» under the Top merchants chart for November, **then** Ask shows that bubble and a local answer; the HTTP capture shows no request; the quota is unchanged. |
| FR-CHAT-08 | **Given** a December budget of EGP 12,000.00 (30 days) and spend EGP 5,184.00 by day 12, **then** the answer says about 8 % faster than the even pace (ideal EGP 4,800.00) and names Dining +EGP 620.00 and Transport +EGP 210.00 against 25 Oct – 5 Nov. **Given** spend EGP 4,500.00, **then** it says he is under pace. |
| FR-CHAT-09 | **Given** the forecast estimates EGP 1,350.00 for 24 Dec from known balances, **then** the answer reads «≈ ١٬٣٥٠ ج.م» and names the starting point. A USD line follows if USD has a forecast. **Given** the forecast switch is off, **then** the chip is not shown. |
| FR-CHAT-10 | **Given** November's biggest day is Fri 13 Nov with EGP 1,940.00 (Carrefour EGP 1,450.00, Groceries), **then** the answer names that day, the amount and Groceries. |
| FR-CHAT-11 | Grammar tests: the three typed questions (ar, en, Arabic-Indic digits) parse to the new intents; «معايا كام في حسابي؟» still parses to `accountBalance`. |
| FR-CHT-22/23 | **Given** one net-worth snapshot, **then** the Net worth card shows the preview, «الرسمة دي بتظهر بعد شهرين. كمّل وهتلاقيها هنا.» and a bar «١ من ٢ شهر». **Given** 6 spend rows in the period, **then** the week pattern shows «٦ من ١٠ عمليات». **Given** no data at all, **then** no bar. |
| RTL/LTR | Golden tests in ar and en for: compare chart with tooltip, category page, chip row, empty state; light and True Black. |

## 9. Domain and copy review needed
- **Saving estimate in tips (BR-CHT-10 (2), A-85):** a spending suggestion, not investment advice, but it states a money figure. Copy review against FR-L10N-04 and the voice guide; "≈" always; never for essential categories.
- **`paceDrivers` wording:** must explain, not blame («ماشي أسرع» is fine; no shaming). Copy review.
- **Labels:** «السنة اللي فاتت» in the mock reads as "last year", not "same month last year". UX to choose a short clear label (e.g. «نفس الشهر السنة اللي فاتت»).

## 10. Open questions (each answerable in one word)

| ID | Question | Options | Recommended | Blocking? |
|---|---|---|---|---|
| OQ-22 | Which charts get "compare" in v1? | (a) Categories, Top merchants, Cards & wallets; (b) Categories only; (c) every chart that follows the period (also 50/30/20, week pattern) | **(a)** — the charts made of named items where "this vs then" per item is meaningful. Not cash flow (already a six-month trend), not "vs average" (already a comparison), not installments, subscriptions, net worth or inflation (fixed horizon or a time line). | BLOCKING for design |
| OQ-23 | "Same month last year" when data does not go back that far? | (a) hide the option; (b) show it greyed with "not enough data" | **(a) hide** | NON-BLOCKING |
| OQ-24 | Category page and today's drill (tap a category → its transactions)? | (a) the page sits in between: a tap opens the page, its button opens the transactions; (b) keep the direct drill and open the page from a separate "details" link | **(a)**. Places, cash-flow bars and card rows keep opening their lists directly. On the Categories tab a row tap opens the page; the tab's own trend card is for Phase 2 to keep or drop. | BLOCKING for design |
| OQ-25 | Is the better empty state (D-113) in scope? | yes / no | **yes** — small, reuses each chart's own minimum rule, helps new users most | NON-BLOCKING |
| OQ-26 | Free or Gold? | (a) all Free; (b) compare and category page Gold; (c) only `paceDrivers` Gold | **(a) all Free**, like all charts now (CHARTS-FREE) and Ask (A-07) | NON-BLOCKING |
| OQ-27 | The pace chart's three chips need new local intents. Build them or drop the chips? | (a) build `paceDrivers`, `monthEndLeft`, `topSpendDay` (FR-CHAT-08…10); (b) drop those chips and give the pace chart only chips that work today | **(a) build** — the mock's three questions are the point of the feature; each is a small local computation on data we already read. Never route them to the online helper. | BLOCKING for scope |

## 11. What this needs next
1. PO answers OQ-22…OQ-27 and approves this draft.
2. A docs task adds pointer rows to `requirements.md` (change log, §2 D-110…D-114, §5.2, §7.13, §7.15, §12, §14, §15) and the OQ rows to `open-questions.md`.
3. Design pass (Phase 2): `charts-plus-ux.md` and copy against the current app (S-21 detail layout with ghost bars, category page, chip row, preview shapes).
4. Technical note (Phase 3): compare queries (same-month-last-year periods, averages for calendar months), slot-carrying chips, three intents, grammar cues. Then tasks.
