# Charts plus — UX (CHARTS-PLUS, M11)

| | |
|---|---|
| Status | **DRAFT — awaiting PO approval** (Phase 2 for CHARTS-PLUS). Written against the app on `main` (2026-12-06) from the start: every section says what it builds on |
| Requirements | `docs/01-requirements/charts-plus.md` v1.0 (D-110…D-114, FR-CHT-09…24, FR-CHAT-07…11, BR-CHT-01…14; PO answers OQ-22…27) |
| Extends | S-20 Charts (v2 Overview / Categories tabs), S-21 Chart detail, S-50 Ask Zaghlol; adds **S-29** |
| Mockups (PO's pick) | `mockups/charts-plus/source/ChartDetail.dc.html`, `CategoryPage.dc.html`, `ChartAsk.dc.html` — Arabic light only. §8 lists every change from them |
| Tokens | `05-theme-2026.md` §0 as built in `app/lib/core/theme/z_tokens.dart`; components `04-design-system.md` §3; voice `06-voice-and-tone.md` |

**New ids taken here:** screen **S-29** (next free in the Insights group; S-26…S-28 are PLAN-AHEAD, S-30 starts Quick add). Components **C-42…C-45** (C-41 was the highest, `plan-ahead-ux.md` §7). Decisions **UX-D-15…UX-D-28**. UX-D-14 (`plan-ahead-ux.md` §10) is the highest UX-D I found by reading the design docs; I could not run grep, so the Lead should confirm no other doc uses UX-D-15+ before merging.

**Words used here.** *P* = the chart's chosen period. *C* = the compared period (or mean). "Month" = budget month («شهر», D-82 names, never «دورة»). "Transactions" are «حركات» in Arabic (the app's word, `insightsV2CatsOpenTxns`, `insightsChartsSeeTransactions`), not the mock's «عمليات».

---


## PO answers (2026-12-06 02:29 Cairo) — design approved; these settle §11

| # | Answer |
|---|---|
| 1 | On the Categories chart detail the compare bars **replace the donut** when a comparison is available (the donut stays on the card and the Overview). |
| 2 | The Categories tab **drops its tip strip and trend card**; a row tap opens S-29. |
| 3 | A chip opens Ask **on top of the chart** with a back button. |
| 4 | The pace chip **follows the real pace** («ليه ماشي أسرع الشهر ده؟» only when faster, otherwise «ماشي إزاي الشهر ده؟»). |
| 5 | Chip row label: **«اسأل زغلول عن الرسم ده»**. |
| 6 | The three mockups are **redrawn** (Arabic light, True Black, English) as a docs task before the UI tasks. |

## 0. What exists today (read from the code)

| Area | As built | File |
|---|---|---|
| S-21 header | round 48 dp back button (start), large title (`ZType.display`), context line «كل الكروت · ج.م · ٢٥ أكتوبر – ٢٤ نوفمبر» (`insightsChartsContext`). **No period control on S-21**: it follows the Charts period (`chartsResolvedPeriodProvider`) | `chart_detail.dart` |
| S-21 bodies | Categories = large donut + `DonutRows` (row tap → drill). Top merchants = `MerchantsBody` rows (tap → drill). Cash flow = bars. Burn rate and Cards & wallets = `GoldChartCard` (a card, not the bare layout). Then the professor explainer (C-15, `ZaghlolAvatar` 104 dp) | `chart_detail.dart`, `gold_chart_card.dart` |
| Not-enough state | `ChartNotEnough` → `ChartThinState`: `ZMascotBubble` (thinking, 40 dp) with `insightsThinNeedTxns` / `insightsThinNeedMonths` / `insightsThinNeedIncome`, fallback for no data. S-21's own Free charts show only `ChartMessage` text (`insightsChartsEmptyFilter` / `insightsChartsEmptyCycle`) | `chart_thin.dart`, `chart_card.dart` |
| Drill | `openChartDrill` → transactions list scoped to category/merchant/period/currency, with total, count and change header | `chart_drill.dart` |
| Categories tab | title card (sort, share strip 14 dp, `CategoryBarRow`s with grey tick for last period). **Row tap selects the row**; under the card a cream tip strip («فواتير · ١٬٢٠٠ ج.م · ١٢ حركة» + «افتح الحركات») and the selected category's six-period trend card | `categories_tab.dart`, `category_rows.dart` |
| Overview "where it went" | top 4 `CategoryBarRow`s, row tap → drill | `category_rows.dart` `WhereItWentCard` |
| Scrub tooltip pattern | inverted pill (fill `text`, text `bg`, radius 12, caption bold + caption), follows the finger, closes on lift | `v2/pace_chart.dart` `_Tip` |
| Ask chips | `ActionChip`s in a horizontal scroller, ≥ 48 dp, label becomes the user bubble, **always answered on the phone**; disabled while Ask is thinking; `tightestDay` chip hidden while the forecast switch is off | `ask_screen.dart` |
| Ask placement | S-50 is the Zaghlol **tab root** (no back button) | `ask_screen.dart` |

---

## 1. Compare on a chart — D-110 (S-21; Categories, Top merchants, Cards & wallets)

### 1.1 Where it sits (UX-D-15)
On S-21 for the three OQ-22 charts, when **at least one compare option is available** (BR-CHT-02), the compare block **replaces the main drawing** (Categories: the large donut; Top merchants: nothing is removed, the block goes above `MerchantsBody`; Cards & wallets: the block goes above the existing card body). The item list stays under it as the full list and the tap target. With **no option available** (first month of data) S-21 is exactly as today: no control, no ghost bars.

Order, top to bottom (RTL reference; LTR mirrors):

| # | Element | Size / tokens | Builds on |
|---|---|---|---|
| 1 | Back button | as built (48 dp, `surface` disc) | `_BackButton` |
| 2 | Title + context line | as built | `ChartCard(bare: true)` |
| 3 | «قارن بـ» caption, 8 dp gap, compare control | caption `ZType.label` `textMuted`; control = **C-35 as built** (Insights segments), each segment ≥ 48 dp high, label `ZType.label`, max 2 lines; 16 dp below | C-35 |
| 4 | Compare block **C-42** | `surface` card, radius `ZRadius.card` 24, padding 16, 1 dp `outline` border in True Black (no shadow): tooltip band → columns → legend → open-period note | new |
| 5 | Zaghlol compare line **C-43** | 12 dp above | new |
| 6 | Question chips **C-44** (Categories, Top merchants only — A-84) | 16 dp above | §3 |
| 7 | Item list | `DonutRows` / `MerchantsBody` / cards body as built; 24 dp above | as built |
| 8 | Explainer (C-15) | as built | `_Explainer` |

Entry: unchanged (S-20 card tap, "Explain" link, Overview links). Exit: back → where the user came from, same scroll. The compare choice never changes the chart period (FR-CHT-09).

### 1.2 Control labels (UX-D-19)
| Segment | Shown when (BR-CHT-02) | Label for a single month P (budget or calendar) | Label for any other P | Key |
|---|---|---|---|---|
| 1 Previous | C has ≥ 1 counted transaction in this currency | P is the current month: «الشهر اللي فات»; a past month: «الشهر اللي قبله» | «الـ٦ شهور اللي قبلهم», «السنة اللي قبلها», «الفترة اللي قبلها» … | **reuse** `ChartPeriodText.prev(resolved)` (`insightsChartsPeriodPrevCycleNow`, `…PrevCycle`, `…PrevMonth(s)`, `…PrevYear`, `…PrevRange`) |
| 2 Average | P is one budget or calendar month **and** ≥ 2 complete earlier months | «متوسط ٣ شهور» / «متوسط شهرين» (EC-87) | hidden | `insightsCompareAverage` + reuse `insightsChartsMonthsCount` |
| 3 Same time last year | data starts on or before C's first day (OQ-23: hidden otherwise) | «نفس الشهر من سنة» | «نفس الفترة من سنة»; **hidden when its dates equal segment 1's** (this year, last 12 months) | `insightsCompareSameLastYear` |

- **Fixes the mock:** «السنة اللي فاتت» read as "last year"; «نفس الشهر من سنة» says "the same month, a year back" in 16 characters and fits a third of the row.
- **Default and memory (A-80):** starts on segment 1; the last pick is remembered app-wide. If the remembered option is not available for this chart/period, the first available one shows **without overwriting** the stored pick.
- **One option only:** no control; the legend names both periods. **None:** today's layout (above).
- Changing a segment: selection haptic (as `ChartPeriodBar`), bars cross-fade 200 ms (`ZMotion.standard`; instant under reduce motion); the selected item stays selected if it is still on the chart.

### 1.3 Columns (C-42)
- **Items:** ranked by P's amount, largest at the **start** edge (right in Arabic). Items with spend only in C follow, ranked by C (EC-84, EC-90). At most `min(6, floor(plotWidth / 48 dp))` groups, the rest folded into «تانية» (`insightsChartsOtherSlice`) — 6 on a 360 dp phone, 5 on 320 dp (UX-D-28). Same counting as the chart without compare (FR-CHT-13).
- **Pair (UX-D-16):** inside each group the **earlier bar sits at the start edge**, P's bar at the end edge — time flows from the start edge like every chart axis (UX-D-01). Bar width = `min(22, groupWidth × 0.36)` dp, 4 dp apart, radius 6, plot height 160 dp + label row.
- **This period bar:** solid fill `paceLineColor` (light `primary` `#0F7A55`, True Black `brandMint` `#62E0AB`).
- **Ghost bar (UX-D-17):** **no fill**, 1.5 dp **dashed** outline (dash 4, gap 3) in `textMuted` (`#4D695C` / `#A8A8A8`), radius 6. Distinguishable without colour (solid vs empty dashed) and visible on True Black (no shadow needed).
- **Zero side:** an item with 0 in P or C shows a 2 dp solid stub (P) or a 2 dp dashed stub (C) on the baseline so "nothing" reads as zero, not missing.
- **Labels:** item name under the group, `ZType.caption`, `textMuted`, centred, **max 2 lines**, ellipsis; the full name is in the tooltip and the screen-reader label. Merchant names and card labels are bidi-isolated; card last-4 never mirrors.
- **Baseline:** 1 dp `outline`. No value axis and no value labels (the tooltip carries values; avoids crowding at 130 %).
- **Selected group:** a `primaryContainer` rounded (12) column behind the pair, full plot height. **Never apricot** (apricot = Add, Gold, Zaghlol's voice).
- **Spending is never red.** Up and down use the same colours; the words say the direction.

### 1.4 Tooltip (FR-CHT-11, UX-D-18)
- **Band, not overlay:** a band above the plot (min 40 dp, grows with text scale) holds the tooltip so it never covers bars and the page never jumps. With nothing selected the band shows the hint «دوس على عمود تشوف تفاصيله» (**reuse** `insightsChartsBarHint`), `caption` `textMuted`.
- **Look:** the pace chart's `_Tip` — fill `text`, text `bg`, radius 12, padding 12/8; centred over the selected group, clamped inside the card.
- **Content (two lines):**
  1. `insightsCompareTipNow`: «فواتير · ١٬٢٠٠ ج.م» (`ZType.label` w700)
  2. `insightsCompareTipThen`: «أكتوبر ٩١٥ ج.م · زادت ٣١٪» (`ZType.caption`) — compared name per §1.5, change per `insightsCompareChange`: up «زادت ٣١٪», down «قلّت ١٢٪», equal «زي ما هي», C = 0 → «جديدة» with no % (EC-83), P = 0 → «قلّت ١٠٠٪، مفيش في نوفمبر» (EC-84). % from `deltaBp`, existing percent format.
- **Opens** on the "changed most" item (BR-CHT-05) when the screen loads, so the screen answers at once; with nothing that changed enough, the band shows the hint.
- **Dismiss / move:** tap another group → moves; tap the selected group again or anywhere outside the plot → closes (band shows the hint). Scrolling does not close it. Back leaves the page.
- **Hide amounts (D-67):** «فواتير · **** ج.م» / «أكتوبر **** ج.م · زادت ٣١٪»; % stays.

### 1.5 Period names (legend, tooltip, Zaghlol line)
| Name of | Single budget month | Single calendar month | Other P | Average | Same time last year |
|---|---|---|---|---|---|
| P and C | D-82 month name («ديسمبر») via `ZDateFormat.cycleMonthName`; year added only when P and C are in different years | month name, same year rule | `ChartPeriodText.range` («٢٥ أكتوبر – ٢٤ نوفمبر») | legend/tooltip «متوسط ٣ شهور» (`insightsCompareAverage`); in sentences «متوسطك» (**reuse** `insightsLegendAverage`) | month name **with year** («ديسمبر ٢٠٢٥») or range with year |

- **Legend** (under the plot, `Wrap`, 16 dp gap, `caption`): 12 dp solid square + name(P); 12 dp dashed-outline square + name(C). Never fixed words like «الشهر ده».
- **Open period note:** when P is still open, one `caption` `textMuted` line under the legend: «ديسمبر لسه ماخلصش، فبقارن بنفس عدد الأيام.» (`insightsCompareOpenNote`, BR-CHT-01 cut).

### 1.6 Zaghlol compare line (C-43, FR-CHT-12)
- **Look:** `zaghlolBg` card (`#FFF3E6` / `#2A2018`), text `zaghlolText`, radius 24, padding 16, **no avatar on S-21** (the explainer already holds the one mascot of the screen, UX-D-21). Then one **C-03 Primary** button, size M (48 dp), full width.
- **Text** = main sentence + rest sentence:
  - main (`insightsCompareLineMain`): «أكبر فرق كان في الفواتير: زاد ٢٨٥ ج.م عن أكتوبر.» / «…: قلّ ٢٨٥ ج.م عن متوسطك.»
  - rest (`insightsCompareLineRest`), from the other items' total change with the same thresholds (A-82): close «الباقي قريب من أكتوبر.», up «والباقي زاد شوية كمان.», down «والباقي قلّ عن أكتوبر.»
  - nothing changed enough (BR-CHT-05, EC-85): `insightsCompareLineFlat` «صرفك في ديسمبر قريب من نوفمبر، مفيش حاجة اتغيرت أوي.» and **no button**.
- **"Other" is never the changed-most item** (it is not one thing and opens nothing); the next named item is used (UX-D-20). Uncategorised can be (it has a page, EC-92).
- **Button per chart:**

| Chart | Label | Opens |
|---|---|---|
| Categories | «شوف الفواتير في نوفمبر» (`insightsCompareOpenCategory`, period = name(P)) | S-29 for that category, P, currency, card filter |
| Top merchants | «شوف حركات كارفور» (`insightsCompareOpenPlace`) | existing drill (`openChartDrill`, merchant, P) |
| Cards & wallets | «افتح CIB •1234» (`insightsCompareOpenCard`) | S-41 (FR-CARD-02) |

- Calm wording, no jokes, no judgement of a rise (FR-L10N-04). Amounts masked with hide amounts; the button stays.

### 1.7 States
| State | What shows |
|---|---|
| Loading | control: one 48 dp `surfaceAlt` pill skeleton; block: `ChartSkeleton` (C-30, after 300 ms); line and chips not shown yet; list and explainer as built |
| Ready | §1.1 |
| Empty (no spend in P **and** C) | today's empty card; no control |
| Not enough data | the chart's not-enough state (§4); no control |
| Error (compare query) | block → `ChartError` (`insightsChartsCardError` + `commonActionTryAgain`); control and line hidden; list and explainer still show |
| Option unavailable | segment hidden (§1.2); never greyed |
| P = day 1 (EC-85) | C cut to 1 day; line usually "flat" (tiny totals) |
| Hide amounts on | tooltip, line and legend amounts `****`; bars, %, names stay |
| One currency / several | S-21 is per currency (opened with a code); compare is within it, never summed. A currency used only in C shows ghost bars only (EC-90) — Phase 3 to make sure S-20's currency switcher still offers it |
| Non-budget-month P | average hidden; labels from §1.2; names per §1.5 |
| Gold-locked | if `chartsOpenToFree` is off: the existing locked detail, none of this |
| Offline / permission | n/a — everything is on the phone |
| Text 130 % | segments 2 lines; item labels 2 lines + ellipsis; band and legend grow; line wraps; no truncation of copy |
| RTL / LTR | groups from the start edge; pair order mirrors; tooltip clamps both ways; chevrons mirror |
| Light / True Black | §6 contrast; no shadows in dark; selected column `primaryContainer` (`#D7F3E5` / `#2A2A2A`) |

---

## 2. Category page — S-29 «صفحة التصنيف» (D-111)

### 2.1 Entry, exit, back (OQ-24 (a), UX-D-22)
| From | Today | Now |
|---|---|---|
| S-21 Categories `DonutRows` row | drill | **S-29** |
| Donut slice tap (S-21, S-20 card) | drill / slice bubble | **S-29** (a bubble's action becomes «شوف التفاصيل», **reuse** `insightsThinSeeDetails`) |
| Overview "where it went" row | drill | **S-29** |
| Categories tab row | selects the row | **S-29**. The tab's selection highlight, cream tip strip and trend card are **removed** — S-29 has all three for every category |
| S-21 compare button (Categories) | — | **S-29** |
| Share strip (Categories tab) | not tappable | stays not tappable: its 14 dp segments can't be 48 dp targets; every category is reachable by its row |
| «تانية» row / slice | — | never opens a page; no chevron, no button role |

Places, cash-flow bars and card rows keep opening their lists directly. S-29 opens on the period, currency and card filter of where it was tapped (A-86). **Back** (button, Android back, iOS swipe) returns to the source with the same scroll position. Pushed in the Insights tab's navigator (bottom bar stays), like S-21.

### 2.2 Layout (top to bottom)
| # | Element | Spec | Builds on |
|---|---|---|---|
| 1 | Back button | as S-21 | `_BackButton` |
| 2 | Title | category name, `ZType.display`; uncategorised = `transactionsListFilterUncategorized` | `categoryDisplayName` |
| 3 | Subtitle | «نوفمبر ٢٠٢٦ · ٣١٪ من صرفك» (`insightsCatPageSubtitle`; period = D-82 name for a budget month, else `ChartPeriodText.range`; share from `shareBp`). Second `caption` line «CIB •1234» only while a card filter is on | `categoryDonut` |
| 4 | Other currencies (FR-CHT-20) | one 48 dp row per other currency: «كمان ٤٠٫٠٠ USD في نفس التصنيف» (`insightsCatPageOtherCurrency`), `bodySmall` `primary`, chevron. Opens S-29 for that currency **replacing** this page (back still returns to the source). Never summed | `insightsV2OtherCurrency` pattern |
| 5 | Three tiles (C-10) | 3 equal columns, 8 dp gap; tile `surface`, radius 16, padding 12/10; label `caption` `textMuted` (max 2 lines); value `titleSmall` w700, **always with currency** («٢٬٠٧٠ ج.م»), shrink-to-fit like `_Stat` | `_Stat` in `hero_pace_card.dart` |
| 6 | Six-period card | `V2Card`, title «الأكل على آخر ست شهور» (**reuse** `insightsV2CatsTrendTitle`), 140 dp painter as `_TrendPainter` + budget line (§2.4) + note | `_TrendCard` |
| 7 | "Where it goes" card | `V2Card`, title «بتتصرف فين» (`insightsCatPagePlacesTitle`), up to 5 places + «تانية» (§2.5) | `_rankedMerchants` |
| 8 | Tip | C-43 **with** a 40 dp static `professor` Zaghlol (no other mascot on S-29) | §2.6 |
| 9 | All transactions | C-03 **Secondary**, size M, full width: «شوف كل حركات الأكل (٢٤)» (`insightsCatPageAllTxns`) → `openChartDrill` (category, P, currency, expenses); hidden when the count is 0 | `openChartDrill` |

Spacing: 16 dp screen padding, 12 dp between blocks, `ZSpacing.xxl` at the end.

### 2.3 Tiles
| Tile | Budget month, budget in this currency | Budget month, no budget | Other P (calendar, range…) / uncategorised / budget in another currency (EC-95) |
|---|---|---|---|
| 1 | «صرفت» (**reuse** `insightsSummarySpent`) + net spend | same | same |
| 2 | «فاضل في الميزانية» (**reuse** `insightsV2StatLeft`) + left (BR-CHT-07, rollover incl.). Over: label «عدّيت الميزانية بـ» (`insightsCatPageOver`), amount in `dangerText` — the label says it, not colour alone | label «من غير ميزانية» (**reuse** `budgetOverviewNotBudgeted`) + 48 dp text button «حط ميزانية» (**reuse** `budgetOverviewEmptyAction`) → S-23 scrolled to this category | «عدد الحركات» (`insightsCatPageCount`) + count |
| 3 | «متوسط الحركة» (`insightsCatPageAvg`) + BR-CHT-06 | same | same; **hidden when the count is 0** (two tiles share the row) |

At 130 % text or below 360 dp the tiles wrap (min tile width 104 dp): two on the first row, one on the second.

### 2.4 Six-period bars with the budget line (FR-CHT-16)
- Buckets as `categoryTrendProvider` (budget months for a budget-month P, else calendar months), ending at P; P's bar full-strength fill and bold label (as built); earlier bars fill at 45 %; an open bucket outlined + 25 % fill and the existing note «آخر عمود لسه مفتوح، فهو لسه بيكبر.» (**reuse** `insightsV2CatsTrendOpen`). **No apricot** for P (mock); labels per D-82.
- **Budget line (budget-month mode only, BR-CHT-08):** dashed 1.5 dp (dash 5, gap 4) in **`text`** (ink `#0F2A20` / white), across all six bars, with the label «الميزانية ٢٬٥٠٠» at the end edge above the line (**reuse** `insightsV2LegendBudget` + `v2AxisMoney`). Ink, not apricot: apricot `#FFB86B` is ≈ 1.8:1 on white and fails 3:1 for a graphic (UX-D-23). The hero pace chart keeps its apricot line as built.
- **Note** under the bars (`caption` `textMuted`): «الخط المتقطّع هو ميزانية الأكل النهارده، مرسوم على كل الشهور.» (`insightsCatPageBudgetNote`) — says it is today's budget for all bars (A-81, OOS-28).
- **No budget / calendar months:** no line, no note.
- **Fewer than 6 periods of data:** six slots stay (stable layout); slots before the user's first data month draw no bar and a muted «–» value; spoken «يونيو: مفيش بيانات» (**reuse** `insightsV2TrendsInOutEmptyA11y`). One period of data still shows its one bar.
- Hide amounts: value labels and the line's amount `****`; bars and line stay.

### 2.5 Where it goes (FR-CHT-17, BR-CHT-09)
- Row (min 48 dp, `InkWell`, tap → drill of that place **in this category** and P): name `titleSmall` · count `caption` `textMuted` «١٦ مرة» (**reuse** `insightsChartsPlaceCount`) · amount `titleSmall` w700 with currency at the end; under it an 8 dp bar (track `surfaceAlt`, fill `paceLineColor`, pill), scaled to the biggest place; mirrors in RTL.
- Up to 5 places, then «تانية» with the rest (no tap); rows with no merchant are grouped as «من غير اسم مكان» (`insightsCatPageNoPlace`), not tappable in v1. Rows + «تانية» add up to tile 1.
- Cash category (`sys:cash`, EC-94): the card shows the donut's existing cash note instead of rows.
- Hide amounts: amounts `****`, counts and bars stay. Same 5 for Free and Gold (A-83).

### 2.6 Tip (FR-CHT-18, BR-CHT-10)
First rule that applies; one line (two sentences at most):

| # | When | Text (AR example) | Key |
|---|---|---|---|
| 1 | top named place ≥ 33 % of the category | «طلبات لوحده ٧٦٠ ج.م، يعني ٣٧٪ من الأكل بره.» — and, **only for a non-essential category** and that place had ≥ 8 transactions in P, append rule 2's sentence | `insightsCatPageTipBigPlace` (+ `insightsCatPageTipSaving`) |
| 2 | non-essential, top place ≥ 8 transactions (rule 1 not met) | «دفعت لطلبات ١٦ مرة في نوفمبر. لو قلّلت مرتين في الأسبوع، توفّر ≈ ٣٨٠ ج.م في الشهر.» | `insightsCatPageTipPlaceCount` + `insightsCatPageTipSaving` |
| 3 | change vs last month exists | «الأكل بره زاد عن أكتوبر بـ ٢٢٠ ج.م.» | **reuse** `insightsExplainCategoriesDeep` |
| 4 | non-essential **and** P is the current month | existing cut tip | **reuse** `insightsExplainCategoriesTip` |
| — | uncategorised (EC-92) | «الحركات دي من غير تصنيف. صنّفها وأنا أقدر أساعدك أكتر.» | `insightsCatPageTipUncategorised` |
| — | nothing applies (e.g. essential with no change) | **no tip card** | — |

- Saving s = average transaction at that place × 2 × 4 (A-85); always "≈"; never for essentials (`essentialCategoryIdsProvider`). Copy review needed (requirements §9).
- Mascot: `professor`, static still (no Rive trigger), 40 dp, ignores pointers. Hide amounts: amounts `****`, % stays.

### 2.7 States
| State | What shows |
|---|---|
| Loading | header at once (name and period are known from the tap); tiles: three 64 dp skeletons; trend: `ChartSkeleton`; places: three 48 dp skeleton rows; tip and button after load |
| Ready | §2.2 |
| Empty (spend became 0 after a change, EC-89) | tiles with 0 (tile 3 hidden), a `caption` line «مفيش صرف على الأكل في نوفمبر.» (`insightsCatPageEmpty`) instead of places; trend still shows history; no tip; no button |
| Error | per section `ChartError` with retry; other sections unaffected |
| Category without budget | §2.3, §2.4 |
| Fewer than 6 months | §2.4 |
| Non-budget-month P | tile 2 = count; calendar-month bars; no line |
| Several currencies | page per currency; other-currency rows (§2.2 #4); never summed |
| Subcategory (EC-93) | page for that id only |
| Hide amounts | every amount `****` incl. tiles, budget label, places, tip; % and counts stay; screen readers say "amount hidden" (`a11yAmounts`) |
| Gold-locked | entry points exist only where the categories chart is open (same gate as today) |
| Offline / permission | n/a |
| Text 130 %, RTL/LTR, light/True Black | tiles wrap; rows grow; bars mirror; True Black: cards `surface` + `outline`, bars `brandMint`, line white |

---

## 3. Ask from a chart — D-112 (chip row C-44 on S-21)

### 3.1 Which chips (A-84, BR-CHT-11/12), in this order
| Chart | 1 | 2 | 3 |
|---|---|---|---|
| Burn rate (سرعة الصرف لحد القبض) | `paceDrivers` — «ليه ماشي أسرع الشهر ده؟» when spend to date is above the even pace (or above last month's same days without a budget); otherwise «ماشي إزاي الشهر ده؟» (UX-D-24) | `monthEndLeft` «هيفضل معايا كام آخر الشهر؟» | `topSpendDay` «إيه أكتر يوم صرفت فيه؟» |
| Categories (صرفت فين) | `topMerchants` «أكتر أماكن بصرف فيها» (**reuse** `chatChipTopMerchants`) | `comparePeriods` «قارن نوفمبر باللي قبله» (`chatChartChipCompare`) | `biggestExpense` «إيه أكبر حاجة صرفتها؟» (**reuse** `chatChipBiggest`) |
| Top merchants | `biggestExpense` (reuse) | `comparePeriods` | `topSpendDay` |
| Cash flow (الداخل والخارج) | `savings` «حوشت كام في نوفمبر؟» (`chatChartChipSavings`) | `comparePeriods` | `monthEndLeft` |
| Other charts | none in v1 (OOS-30) | | |

- `{period}` in a chip = `ChartPeriodText.now(resolved)` («الشهر ده», «الشهر اللي فات», «آخر ٦ شهور»…) — the existing chips `chatChipCompare` / `chatChipSavings` say «الشهر ده» and would be wrong for a past period, so chart chips get their own keys (UX-D-25).
- **Hidden when unavailable:** `paceDrivers` and `monthEndLeft` only while P is the current budget month (BR-CHT-12); `monthEndLeft` also hidden while the forecast switch is off (`askForecastEnabledProvider`, EC-96). Hidden chips leave no gap; the order of the rest stays.
- The row shows with **≥ 1 chip** (e.g. Burn rate on last month: only «إيه أكتر يوم صرفت فيه؟»); with 0 it is absent.
- Shown only when the chart is **ready**: not while loading, in error, not enough data, unsupported period or locked.
- The pace label needs the pace state; until it is known the neutral «ماشي إزاي الشهر ده؟» shows (no flicker to the other label after load is acceptable at most once).

### 3.2 Look and place
- Under the compare line (compare charts) or directly under the chart (Burn rate, Cash flow), above the item list and the explainer.
- Label row: 18 dp `chat_bubble_outline` icon (not the mascot) + «اسأل زغلول عن الرسم ده» (`chatChartChipsLabel`), `caption`/`label` `textMuted`, 8 dp below.
- Chips **wrap** (`Wrap`, 8 dp spacing and run spacing; never a horizontal scroller here): min height **48 dp**, stadium shape, padding 14 dp horizontal; light `surface` + 1 dp `outline`, dark `surfaceAlt` + 1 dp `outline`; **no shadow** in either theme; label `ZType.label` `text`, up to 2 lines at 130 %, never truncated. Material `ActionChip` / Cupertino button family.
- While Ask is answering something (`thinking`), chips are disabled (38 % opacity) with the same hint, as Ask's own chips.

### 3.3 Opening Ask (UX-D-24)
- Tap → selection haptic → **S-50 pushed over S-21** inside the Insights tab (bottom bar stays; the user does not land on another tab). The pushed S-50 has the round back button at the start of its header row before «اسأل زغلول»; everything else as built (menu, roast toggle, input, its own chips).
- The chip text appears as the **user bubble exactly as tapped**; the typing row; then the **local** answer (bound intent + P, currency, category slots). Nothing is sent, no quota is used, even with the online helper on and consented (FR-CHAT-07). Answers follow hide amounts and "one figure per currency, primary first" (BR-CHT-13).
- It is the same session chat as the Zaghlol tab (UX-A-04): the question and answer are there later too.
- Back → S-21 at the same scroll. Follow-up typing from the pushed S-50 behaves exactly like the tab (may reach the online helper after consent — only chips are guaranteed local).
- Roast mode on: the three new intents have no roast variant; they answer in the normal tone.
- Answer poses: `paceDrivers` → `professor` (explains); `monthEndLeft` → `tourGuide`; others as built (`proud`). Never `shocked` for these.

### 3.4 Answer copy for the new intents (FR-CHAT-08…10; keys in §7)
| Intent | Case | AR example |
|---|---|---|
| `paceDrivers` | above pace | «لحد يوم ١٢ صرفت ٥٬١٨٤ ج.م، أسرع من الميزانية بحوالي ٨٪ (المفروض ٤٬٨٠٠ ج.م).» + «أكتر حاجات زادت عن نفس الأيام من الشهر اللي فات: الأكل بره (+٦٢٠ ج.م)، المواصلات (+٢١٠ ج.م).» |
| | under / on pace | «لحد يوم ١٢ صرفت ٤٬٥٠٠ ج.م، أبطأ من الميزانية بحوالي ٦٪. ماشي كويس.» / «…ماشي على قد الميزانية بالظبط تقريباً.» |
| | no budget | «مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات: صرفت ٥٬١٨٤ ج.م، أكتر بـ ٤٠٠ ج.م.» |
| | no category rose clearly | «مفيش تصنيف واحد زاد أوي، الزيادة متوزعة.» |
| `monthEndLeft` | estimate ≥ 0 | «آخر الشهر (٢٤ ديسمبر) هيفضل معاك ≈ ١٬٣٥٠ ج.م.» + the forecast's starting-point line (**reuse** the S-26 FR-FCST-05 keys) |
| | estimate < 0 | «آخر الشهر (٢٤ ديسمبر) ممكن تبقى ناقص ≈ ٢٠٠ ج.م.» (calm, no warning colour) |
| `topSpendDay` | found | «أكتر يوم صرفت فيه في نوفمبر كان الجمعة ١٣ نوفمبر: ١٬٩٤٠ ج.م، وأغلبه على البقالة.» |
| any | no data | existing no-data answer (EC-33), **reuse** |

---

## 4. Better empty state — D-113 (C-45)

### 4.1 Where
Everywhere a chart shows "not enough data" today: S-20 list cards (`GoldChartCard` → `ChartNotEnough`), S-21 (Free charts' `ChartMessage` and Gold charts' card), Insights v2 cards that use `ChartThinState`. Same component everywhere.

### 4.2 Layout (stacked, top to bottom)
1. **Preview shape** — 80 dp high, full width, fixed drawing (not the user's data), decorative (`ExcludeSemantics`). Stacked **above** the line, not behind it, so text contrast is never reduced.
2. **Zaghlol line** — as built (`ZMascotBubble`, thinking, 40 dp), text from the existing `insightsThin*` lines; new copy only for places (`insightsThinNeedPlaces`, FR-CHT-24).
3. **Progress** (only when the reason has a count, FR-CHT-23): a row with «٦ من ١٠ حركات» at the start and «فاضل ٤ حركات» at the end (`caption` `textMuted`), then an 8 dp bar (track `primaryContainer` light / `surfaceAlt` dark, fill `paceLineColor`, pill; fills from the start edge, mirrors).
4. Existing action and "today's number" line (net worth) as built.

On **S-21**, while the chart is not enough, the explainer is hidden (it would only repeat "needs more data") — keeps one mascot on the screen (UX-D-26).

### 4.3 Preview shapes (5 shapes for 12 charts)
| Shape | Drawing | Charts |
|---|---|---|
| Columns | 6 rounded columns of mixed height | Cash flow, This month vs average, Installments |
| Ring | donut, 3 segments | Categories, 50/30/20 |
| Rows | 4 horizontal bars, decreasing | Top merchants, Subscriptions, Cards & wallets |
| Line | rising curve with soft area under it | Burn rate, Net worth, Personal inflation |
| Grid | 7 × 4 cells of mixed tint | Week pattern (day / hour) |

Style: light — fill `primaryContainer` at 70 %, stroke `primary` at 35 %, dotted (2 / 7), round caps (as the mock). True Black — fill `surfaceAlt`, stroke `brandMint` at 30 %. Static always: no shimmer, so it never looks like the loading skeleton (which is solid `surfaceAlt` blocks with no text); reduce motion changes nothing.

### 4.4 Progress per reason (BR-CHT-14, from `ChartThresholds`, never a fixed "30 days")
| Reason | Unit | Example | Bar |
|---|---|---|---|
| `tooFewTransactions` (week pattern, 10) | transactions | «٦ من ١٠ حركات · فاضل ٤ حركات» | yes |
| `tooFewCycles` (vs average, 2 complete months) | months | «١ من ٢ شهر · فاضل شهر» | yes |
| `tooFewSnapshots` (net worth, 2; one per month, A-20) | months | «١ من ٢ شهر · فاضل شهر» | yes |
| `tooFewMerchants` (inflation, 3) | places | «١ من ٣ أماكن · فاضل مكانين» | yes |
| `noData`, `noIncome` | — | — | **no bar** |

Progress = min(have, need) ÷ need. Digits on both sides of «من» (UX-D-27) so the two numbers compare at a glance. At `have = need` the real chart shows (EC-97). **Reduced motion:** the bar never animates; with motion on it may grow once in 200 ms on first show.

---

## 5. Accessibility

| Element | Screen-reader label (key) | Target / notes |
|---|---|---|
| Compare block | `insightsCompareChartA11y` «رسم بيقارن نوفمبر بأكتوبر. دوس على أي عمود تسمع الفرق.» | container |
| Compare group | `insightsCompareGroupA11y` «فواتير: نوفمبر ١٬٢٠٠ ج.م، أكتوبر ٩١٥ ج.م، زادت ٣١٪» via `a11yAmounts` (masked → "amount hidden"); role button, selected state | whole group column, ≥ 48 dp wide (§1.3), full plot height |
| Tooltip band | polite live region, same text as the group; hint text when empty | not focusable on its own |
| Control | C-35 as built: segment label + selected state | ≥ 48 dp high |
| Legend | read as text («ديسمبر، نوفمبر») | — |
| Compare line + button | line read as one node; button label as shown | 48 dp |
| S-29 tiles | «صرفت: ٢٬٠٧٠ ج.م» pattern of `_Stat` | budget link 48 dp |
| S-29 bars | `insightsV2CatsTrendA11y` (reuse) + `insightsCatPageTrendBudgetA11y` «الميزانية النهارده ٢٬٥٠٠ ج.م» | — |
| S-29 places | `insightsChartsPlaceRowA11y` (reuse) | rows 48 dp |
| Category rows (all entry points) | existing row label + hint `insightsCatPageOpenHint` «بيفتح صفحة التصنيف»; `DonutRows` switch to `insightsChartDetailLegendRowPageA11y` (the old label says «اضغط تشوف الحركات») | rows 48 dp |
| Chips | label = chip text; hint `chatChartChipHint` «بيفتح اسأل زغلول ويجاوب من على موبايلك»; disabled state announced | ≥ 48 dp |
| Progress | `insightsThinProgressA11y` «٦ من ١٠ حركات، فاضل ٤ حركات» as one node with progress semantics | — |
| Preview shape | excluded | — |

**Contrast** (computed from the `z_tokens.dart` hex values, WCAG relative luminance):

| Pair | Light | True Black | Need |
|---|---|---|---|
| Ghost outline `textMuted` on `surface` | `#4D695C`/`#FFFFFF` **6.0** | `#A8A8A8`/`#141414` **7.7** | 3:1 |
| Mock ghost (ink 45 % ≈ `#939F9B`) on white — rejected | 2.7 ✘ | — | 3:1 |
| This-period bar on `surface` | `#0F7A55` **5.3** | `#62E0AB` **11.2** | 3:1 |
| Tooltip text on fill | `#F3FBF7` on `#0F2A20` **14.5** | `#000000` on `#FFFFFF` **21** | 4.5:1 |
| Budget line `text` on `surface` | **15.3** | **18.4** | 3:1 |
| Over-budget amount `dangerText` on `surface` | `#9E3F27` **6.6** | `#F2A08B` (theme doc 8.6) | 4.5:1 |
| Progress fill on track | `#0F7A55` on `#D7F3E5` **4.5** | `#62E0AB` on `#222222` **9.7** | 3:1 |
| Chip text | ink on white **15.3** | white on `#222222` **15.9** | 4.5:1 |
| C-43 text | `zaghlolText` on `zaghlolBg` (theme doc 14.0) | (theme doc 13.3) | 4.5:1 |

Dynamic type to 130 %: covered per section. Minimum text 12 sp.

---

## 6. Platform, motion, mascot
- **Android:** Material 3 families (segmented button look of C-35 as built, `ActionChip`, `InkWell` rows), predictive back on S-29 and the pushed S-50. **iOS:** swipe-back on both; light selection haptic on segment change and chip tap (`ZHaptics.ui(selection)`); no other platform difference.
- **Motion:** cross-fade 200 ms on compare switch; tooltip moves without animation; nothing loops. Reduce motion: no cross-fade, no progress grow.
- **Mascot moments (no new poses or Rive inputs):** S-21 keeps one mascot (explainer `professor`); C-43 on S-21 has no avatar; S-29 tip `professor` still 40 dp; empty state `thinking` 40 dp as built; Ask answers per §3.3.

---

## 7. Copy table

Keys follow `app_en.arb` (camelCase, `insights…` / `chat…`). Digits follow the digits setting (Arabic-Indic default in Arabic; Western in English). Money via the existing money formatter: AR «١٬٢٠٠ ج.م», other currencies with ISO code «٤٠٫٠٠ USD»; EN "EGP 1,200". English says "month", never "cycle". Placeholders in `{}`; `{count}` keys use ICU plural on the int; `{trend}` uses ICU select.

### 7.1 New keys (40)
| # | Key | AR | EN | Max (AR chars) |
|---|---|---|---|---|
| 1 | `insightsCompareWith` | قارن بـ | Compare with | 12 |
| 2 | `insightsCompareAverage(months)` | متوسط {months} | Average of {months} | 20 (segment, 2 lines) |
| 3 | `insightsCompareSameLastYear(kind)` select month/other | month: نفس الشهر من سنة · other: نفس الفترة من سنة | month: Same month last year · other: Same time last year | 20 |
| 4 | `insightsCompareOpenNote(now)` | {now} لسه ماخلصش، فبقارن بنفس عدد الأيام. | {now} isn't over yet, so I compare the same number of days. | 60 |
| 5 | `insightsCompareTipNow(item, amount)` | {item} · {amount} | {item} · {amount} | 40 |
| 6 | `insightsCompareTipThen(name, amount, change)` | {name} {amount} · {change} | {name} {amount} · {change} | 45 |
| 7 | `insightsCompareChange(trend, pct, now)` select up/down/same/new/gone | up: زادت {pct} · down: قلّت {pct} · same: زي ما هي · new: جديدة · gone: قلّت {pct}، مفيش في {now} | up: up {pct} · down: down {pct} · same: no change · new: new · gone: down {pct}, none in {now} | 30 |
| 8 | `insightsCompareChartA11y(now, compared)` | رسم بيقارن {now} بـ{compared}. دوس على أي عمود تسمع الفرق. | Chart comparing {now} with {compared}. Tap a column to hear the difference. | — (spoken) |
| 9 | `insightsCompareGroupA11y(item, now, amount, compared, amount2, change)` | {item}: {now} {amount}، {compared} {amount2}، {change} | {item}: {now} {amount}, {compared} {amount2}, {change} | — |
| 10 | `insightsCompareLineMain(trend, item, delta, compared)` select up/down | up: أكبر فرق كان في {item}: زاد {delta} عن {compared}. · down: أكبر فرق كان في {item}: قلّ {delta} عن {compared}. | up: The biggest change was {item}: up {delta} on {compared}. · down: The biggest change was {item}: down {delta} on {compared}. | 80 |
| 11 | `insightsCompareLineRest(trend, compared)` select up/down/other | up: والباقي زاد شوية كمان. · down: والباقي قلّ عن {compared}. · other: الباقي قريب من {compared}. | up: The rest went up a little too. · down: The rest came down from {compared}. · other: The rest is close to {compared}. | 40 |
| 12 | `insightsCompareLineFlat(now, compared)` | صرفك في {now} قريب من {compared}، مفيش حاجة اتغيرت أوي. | {now} looks a lot like {compared}. Nothing changed much. | 70 |
| 13 | `insightsCompareOpenCategory(item, period)` | شوف {item} في {period} | See {item} for {period} | 30 (button) |
| 14 | `insightsCompareOpenPlace(place)` | شوف حركات {place} | See {place} transactions | 30 |
| 15 | `insightsCompareOpenCard(card)` | افتح {card} | Open {card} | 25 |
| 16 | `insightsCatPageSubtitle(period, share)` | {period} · {share} من صرفك | {period} · {share} of your spending | 40 |
| 17 | `insightsCatPageOtherCurrency(amount)` | كمان {amount} في نفس التصنيف | Plus {amount} in this category | 40 |
| 18 | `insightsCatPageAvg` | متوسط الحركة | Average transaction | 16 (tile label, 2 lines) |
| 19 | `insightsCatPageCount` | عدد الحركات | Transactions | 16 |
| 20 | `insightsCatPageOver` | عدّيت الميزانية بـ | Over budget by | 16 |
| 21 | `insightsCatPageBudgetNote(name)` | الخط المتقطّع هو ميزانية {name} النهارده، مرسوم على كل الشهور. | Dashed line: today's {name} budget, drawn across every month. | 70 |
| 22 | `insightsCatPageTrendBudgetA11y(amount)` | الميزانية النهارده {amount} | Today's budget {amount} | — |
| 23 | `insightsCatPagePlacesTitle` | بتتصرف فين | Where it goes | 16 |
| 24 | `insightsCatPageNoPlace` | من غير اسم مكان | No place name | 20 |
| 25 | `insightsCatPageAllTxns(category, count, n)` plural | other: شوف كل حركات {category} ({n}) · one: شوف حركة {category} | other: See all {category} transactions ({n}) · one: See the {category} transaction | 35 (button, 2 lines) |
| 26 | `insightsCatPageTipBigPlace(place, amount, share, category)` | {place} لوحده {amount}، يعني {share} من {category}. | {place} alone is {amount}, {share} of your {category}. | 70 |
| 27 | `insightsCatPageTipPlaceCount(place, times, period)` | دفعت لـ{place} {times} في {period}. | You paid {place} {times} in {period}. | 50 |
| 28 | `insightsCatPageTipSaving(saving)` | لو قلّلت مرتين في الأسبوع، توفّر ≈ {saving} في الشهر. | Two fewer a week saves ≈ {saving} a month. | 60 |
| 29 | `insightsCatPageTipUncategorised` | الحركات دي من غير تصنيف. صنّفها وأنا أقدر أساعدك أكتر. | These have no category yet. Sort them and I can help more. | 60 |
| 30 | `insightsCatPageEmpty(category, period)` | مفيش صرف على {category} في {period}. | No {category} spending in {period}. | 50 |
| 31 | `insightsCatPageOpenHint` | بيفتح صفحة التصنيف | Opens the category page | — |
| 32 | `insightsChartDetailLegendRowPageA11y(category, amount, percent)` | {category}: {amount}، {percent}. اضغط تفتح صفحته | {category}: {amount}, {percent}. Tap to open its page | — |
| 33 | `insightsThinNeedPlaces(count, n)` plural | other: محتاج أسعار من {n} مكان كمان عشان الرسم ده يبان. · few: …{n} أماكن… · two: محتاج أسعار من مكانين كمان… · one: …من مكان كمان… | I need prices from {n} more places for this chart to show. (one: 1 more place) | 70 |
| 34 | `insightsThinProgressTxns(count, have, need)` plural on need | few: {have} من {need} حركات · other: {have} من {need} حركة | {have} of {need} transactions | 25 |
| 35 | `insightsThinProgressMonths(count, have, need)` | few: {have} من {need} شهور · other: {have} من {need} شهر | {have} of {need} months | 25 |
| 36 | `insightsThinProgressPlaces(count, have, need)` | few: {have} من {need} أماكن · other: {have} من {need} مكان | {have} of {need} places | 25 |
| 37 | `insightsThinLeft(what)` | فاضل {what} | {what} to go | 20 |
| 38 | `insightsChartsTxnsCount(count, n)` plural | other: {n} حركة · few: {n} حركات · two: حركتين · one: حركة | other: {n} transactions · one: 1 transaction | 15 |
| 39 | `insightsChartsPlacesCount(count, n)` plural | other: {n} مكان · few: {n} أماكن · two: مكانين · one: مكان | other: {n} places · one: 1 place | 15 |
| 40 | `insightsThinProgressA11y(progress, left)` | {progress}، {left} | {progress}, {left} | — |

### 7.2 New chat keys (15)
| # | Key | AR | EN | Max |
|---|---|---|---|---|
| 41 | `chatChartChipsLabel` | اسأل زغلول عن الرسم ده | Ask Zaghlol about this chart | 30 |
| 42 | `chatChartChipPaceFaster` | ليه ماشي أسرع الشهر ده؟ | Why am I spending faster this month? | 30 (chip) |
| 43 | `chatChartChipPaceHow` | ماشي إزاي الشهر ده؟ | How's my pace this month? | 30 |
| 44 | `chatChartChipMonthEnd` | هيفضل معايا كام آخر الشهر؟ | How much will I have left at month end? | 30 |
| 45 | `chatChartChipTopDay` | إيه أكتر يوم صرفت فيه؟ | Which day did I spend the most? | 30 |
| 46 | `chatChartChipCompare(period)` | قارن {period} باللي قبله | Compare {period} with the one before | 35 |
| 47 | `chatChartChipSavings(period)` | حوشت كام في {period}؟ | How much did I save in {period}? | 35 |
| 48 | `chatChartChipHint` | بيفتح اسأل زغلول ويجاوب من على موبايلك | Opens Ask Zaghlol, answered on your phone | — |
| 49 | `chatAnswerPace(trend, day, spent, pct, ideal)` select up/down/other | up: لحد يوم {day} صرفت {spent}، أسرع من الميزانية بحوالي {pct} (المفروض {ideal}). · down: لحد يوم {day} صرفت {spent}، أبطأ من الميزانية بحوالي {pct}. ماشي كويس. · other: لحد يوم {day} صرفت {spent}، ماشي على قد الميزانية تقريباً. | up: By day {day} you've spent {spent}, about {pct} ahead of your budget's even pace ({ideal}). · down: By day {day} you've spent {spent}, about {pct} under your budget's even pace. Nice and steady. · other: By day {day} you've spent {spent}, right about on pace. | 110 |
| 50 | `chatAnswerPaceNoBudget(trend, spent, delta)` select up/down/other | up: مفيش ميزانية، فقارنتك بنفس الأيام من الشهر اللي فات: صرفت {spent}، أكتر بـ {delta}. · down: …أقل بـ {delta}. · other: …زيه تقريباً. | up: No budget set, so I compared with the same days last month: {spent}, {delta} more. · down: …{delta} less. · other: …about the same. | 110 |
| 51 | `chatAnswerPaceDrivers(list)` | أكتر حاجات زادت عن نفس الأيام من الشهر اللي فات: {list}. | What rose most against the same days last month: {list}. | 110 |
| 52 | `chatAnswerPaceDriverItem(category, delta)` | {category} (+{delta}) | {category} (+{delta}) | 40 |
| 53 | `chatAnswerPaceNoDrivers` | مفيش تصنيف واحد زاد أوي، الزيادة متوزعة. | No single category jumped; it's spread out. | 60 |
| 54 | `chatAnswerMonthEnd(trend, date, amount)` select left/short | left: آخر الشهر ({date}) هيفضل معاك ≈ {amount}. · short: آخر الشهر ({date}) ممكن تبقى ناقص ≈ {amount}. | left: At month end ({date}) you'll have ≈ {amount} left. · short: At month end ({date}) you may be short by ≈ {amount}. | 70 |
| 55 | `chatAnswerTopSpendDay(span, day, amount, category)` | أكتر يوم صرفت فيه {span} كان {day}: {amount}، وأغلبه على {category}. | Your biggest day {span} was {day}: {amount}, mostly on {category}. | 100 |

**Total new strings: 55 keys** (some with select / plural forms).

### 7.3 Reused as they are
`insightsChartsBarHint`, `insightsChartsOtherSlice`, `insightsLegendAverage`, `insightsChartsMonthsCount`, `insightsChartsPeriodPrevCycleNow`, `insightsChartsPeriodPrevCycle`, `insightsChartsPeriodPrevMonth`, `insightsChartsPeriodPrevMonths`, `insightsChartsPeriodPrevYear`, `insightsChartsPeriodPrevRange`, `insightsChartsPeriodNow*` (chip `{period}`), `insightsChartsCardError`, `commonActionTryAgain`, `commonActionBackA11y`, `insightsSummarySpent`, `insightsV2StatLeft`, `budgetOverviewNotBudgeted`, `budgetOverviewEmptyAction`, `insightsV2CatsTrendTitle`, `insightsV2CatsTrendOpen`, `insightsV2CatsTrendA11y`, `insightsV2CatsTrendItem(Open)`, `insightsV2TrendsInOutEmptyA11y`, `insightsV2LegendBudget`, `insightsChartsPlaceCount`, `insightsChartsPlaceRowA11y`, `insightsExplainCategoriesDeep`, `insightsExplainCategoriesTip`, `insightsThinNeedTxns`, `insightsThinNeedMonths`, `insightsThinNeedIncome`, `insightsThinNoData`, `insightsThinSeeDetails`, `transactionsListFilterUncategorized`, `chatChipTopMerchants`, `chatChipBiggest`, `chatMainTitle`, the S-26 forecast starting-point keys (FR-FCST-05), the existing Ask no-data answer, `a11yAmounts` masking text.

**No longer used after this change:** the Categories tab tip strip (`insightsV2CatsTip`, `insightsV2CatsOpenTxns` there) and the `DonutRows` label `insightsChartDetailLegendRowA11y` — keep the keys until the task that removes their last use.

---

## 8. Differences from the mockups the PO saw
| # | Mock | This spec | Why |
|---|---|---|---|
| 1 | Segment «السنة اللي فاتت» | «نفس الشهر من سنة» / «نفس الفترة من سنة»; hidden when it equals segment 1 | reads as "same month last year" (requirements §9) |
| 2 | Segment 1 and legend «الشهر اللي فات» / «الشهر ده» | the app's real names (§1.2, §1.5) | FR-CHT-10; wrong for past periods |
| 3 | Selected bar apricot | `primaryContainer` column behind the pair; bars keep their colours | apricot = Add, Gold, Zaghlol only |
| 4 | Ghost before/after: this period at the start edge | earlier period at the start edge | UX-D-01 time direction |
| 5 | Ghost outline ink at 45 % | `textMuted` solid dashed | 2.7:1 fails 3:1 |
| 6 | "Pin to Home" and "Share" buttons; "Explain" as a third button | removed (D-114, OOS-25/26); "Explain" stays as today's explainer bubble | PO choice |
| 7 | Bird glyph on the compare card and chip label | none on S-21 (one mascot per screen); chat icon on the chip label; S-29 tip has a real 40 dp Zaghlol | design-system §4 rule |
| 8 | Chips 44 dp | 48 dp | app minimum |
| 9 | Chip label «عن الرسمة دي» | «عن الرسم ده» | the app's existing chart lines say «الرسم ده» (`insightsThin*`) |
| 10 | Category tiles without currency; «الشهر ده», «متوسط العملية» | currency always; «صرفت», «متوسط الحركة»; tile 2 switches per §2.3 | FR-CHT-15; app glossary («حركة») |
| 11 | Trend title «شهر بشهر», note «الخط المنقّط هو ميزانية الأكل», P bar apricot | existing «الأكل على آخر ست شهور»; note says today's budget on every month; P bar full-strength green | A-81; apricot rule |
| 12 | "Where it goes" rows are subcategories (سوبر ماركت، مطاعم، قهاوي) | places (merchants) with counts, «تانية», «من غير اسم مكان» | BR-CHT-09 |
| 13 | Tip «توفّر حوالي ٢٤٠ ج.م» | «≈» and the A-85 formula; never for essentials | BR-CHT-10 |
| 14 | Button «شوف كل عمليات الأكل (٢٤)» | «شوف كل حركات الأكل (٢٤)» | app's word |
| 15 | Pace page title «معدل الصرف», drawn as a new page | it is the existing Burn rate S-21 («سرعة الصرف لحد القبض»); only the chip row is new | app as built |
| 16 | Empty state «٩ أيام من ٣٠», «بعد أول شهر كامل» | the chart's own rule and unit; existing lines | FR-CHT-23/24 |
| 17 | Arabic light only | RTL + LTR, light + True Black specified here; mockups need dark and English variants before UI tasks (as PLAN-AHEAD §11.6) | NFR |

---

## 9. Navigation and inventory additions
```
Tab 2 Insights ─ Charts (Overview / Categories / Trends)
   ├─ Overview "where it went" row ──► S-29 Category page
   ├─ Categories tab row ───────────► S-29
   └─ S-21 Chart detail
        ├─ Categories rows / slice / compare button ─► S-29 ─► S-11 drill (all its transactions, a place)
        │                                                └─ budget link ─► S-23
        ├─ Top merchants compare button ─► S-11 drill (place)
        ├─ Cards compare button ─► S-41
        └─ chip ─► S-50 Ask (pushed, back to S-21)
```
Inventory row to add to `02-screen-inventory.md`: **S-29 | Category page | صفحة التصنيف | Screen | F | FR-CHT-14…20 (`charts-plus.md`)**. Components to add to `04-design-system.md` (pointer, as PLAN-AHEAD did): **C-42** Compare chart (control + grouped columns with ghost bars + tooltip band + legend), **C-43** Zaghlol note (cream line, optional 40 dp still avatar, optional one button), **C-44** Chart question chips (label row + wrapping chips), **C-45** Not-enough preview (shape + line + progress).

---

## 10. Design decisions
| ID | Decision |
|---|---|
| UX-D-15 | On the three compare charts, the compare block replaces the main drawing when ≥ 1 option exists; the item list stays below; with no option S-21 is unchanged |
| UX-D-16 | In each pair the earlier bar sits at the start edge (time direction, UX-D-01) |
| UX-D-17 | Ghost bar = empty, dashed `textMuted` outline; selection = `primaryContainer` column, never apricot |
| UX-D-18 | Tooltip lives in a reserved band above the plot; opens on the changed-most item; closes on a second tap or a tap outside |
| UX-D-19 | Segment 1 reuses the app's "previous period" names; segment 3 is «نفس الشهر من سنة» and hides when it duplicates segment 1; one option → no control |
| UX-D-20 | «تانية» is never the changed-most item and never opens a page |
| UX-D-21 | One mascot per screen: no avatar on S-21's compare line and chips; S-29's tip has a 40 dp still `professor` |
| UX-D-22 | Categories tab rows open S-29; the tab's selection, tip strip and trend card are removed; the share strip stays non-interactive |
| UX-D-23 | S-29's budget line is ink dashed (not apricot) for 3:1 contrast |
| UX-D-24 | Chips open S-50 pushed over S-21 (back returns to the chart, same session chat); chips show only on a ready chart, the row with ≥ 1 chip; the pace chip's label follows the pace state |
| UX-D-25 | Chart chips with a period get their own keys with `{period}`; period-neutral existing chips are reused |
| UX-D-26 | Five preview shapes cover the twelve charts, stacked above the line, static; S-21 hides the explainer while its chart is not enough |
| UX-D-27 | Progress shows digits on both sides («٦ من ١٠ حركات») plus "N left" |
| UX-D-28 | Compare shows `min(6, floor(plot width / 48 dp))` groups so each stays a 48 dp target |

## 11. For the PO (each has a recommended default)
1. **Donut on S-21 Categories:** the compare columns replace the big donut (rows stay). *Recommended: yes* (one drawing, less scrolling). Alternative: keep the donut above the compare block.
2. **Categories tab:** row tap opens the category page and the tab drops its own tip strip and trend card. *Recommended: yes* (they move into the page; no two places for the same thing).
3. **Opening Ask from a chip:** pushed over the chart with a back button, rather than switching to the Zaghlol tab. *Recommended: pushed* (the user returns to the chart with one back).
4. **Pace chip wording:** «ليه ماشي أسرع الشهر ده؟» only when spending really is faster, else «ماشي إزاي الشهر ده؟». *Recommended: yes* (a chip never claims something untrue).
5. **Chip row label:** «اسأل زغلول عن الرسم ده» instead of the requirement's «الرسمة دي». *Recommended: «الرسم ده»* (matches the app's existing chart lines).
6. **Mockups:** redraw the three artboards with these changes in Arabic light, True Black and English before the UI tasks. *Recommended: yes*, as for PLAN-AHEAD.
