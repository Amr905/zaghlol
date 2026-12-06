# Charts plus: technical specification (CHARTS-PLUS, M11)

| | |
|---|---|
| Status | **DRAFT, awaiting PO approval** (Phase 3 for CHARTS-PLUS) |
| Date | 2026-12-06 |
| Requirements | `docs/01-requirements/charts-plus.md` v1.0 (D-110…D-114; PO answers OQ-22…27) |
| Design | `docs/02-design/charts-plus-ux.md` (PO answers 1–6, 2026-12-06 02:29) |
| Written against | `main` at `91b09f1` (schema v9, Insights v2, PLAN-AHEAD built). Every rule below names the code it builds on ("as built" pass from the start) |
| ADR | **None needed.** The one switch follows ADR-028 as is (§6). Nothing else is a new architectural choice |


## PO answers (2026-12-06 02:39 Cairo) — technical spec approved

- The proposed changes in §9 are **accepted as written** (no card filter; drill `chartScope` so the button count equals the list; «وأكبر جزء منه على»; ±3 % "on pace" band; currency list adds the previous period's currencies only; drill header and place rows aligned on the donut slice; chips carry a `ChartPeriod`; A-82 threshold on the larger total).
- `ChartsPlusGate.enabled` stays **false on `main`** until the verification task turns it on.
- The two inflation-chart fixes (the `have` count; "places" not "months") are in scope.

## 0. In one paragraph

Everything runs on the phone from data the app already reads. **No schema change (stays v9, no migration), no backend change, nothing new leaves the phone.** The privacy contract test needs no new allowance. New pure maths goes in `packages/zaghlol_domain/lib/charts/`. Period algebra stays next to `ChartPeriodSelection` in `app/lib/features/insights/domain/`, which is already pure Dart. Every new query reuses `ChartRepository`'s `_spend` / `_base` conditions, so hidden accounts, internal transfers, links and cash cover follow the charts exactly. Chart chips carry an already-resolved period and can't reach the online helper by construction (§4.4). This spec changes 6 things in the approved documents (§9).

## 1. Schema

**None.** Every figure is computed live from `transactions`, `offset_links`, `categories`, `budgets`, `accounts` and the forecast read model. The one remembered choice is a new **settings key**, not a table. It travels whole in backups, like `charts.period` (plan-ahead §2, T-399):

| Key | Type | Default |
|---|---|---|
| `charts.compare` | `previous` \| `average` \| `lastYear` | `previous` (A-80) |

Considered and rejected: a cache table of per-category monthly sums for compare and trends. It would need invalidation on every edit, re-categorisation and hidden-account toggle (EC-88/89), and the queries already fit the budget (§7).

## 2. Compare read model (D-110)

### 2.1 Where the code goes
| Piece | Location |
|---|---|
| Period algebra | `app/lib/features/insights/domain/chart_compare_periods.dart`. It is pure Dart and needs `ChartPeriod` / `ResolvedChartPeriod` (app types), so it stays beside `chart_period_selection.dart` |
| Money maths | `packages/zaghlol_domain/lib/charts/compare_rules.dart` (plain `int` minor units + ids; exported from `zaghlol_domain.dart`) |
| SQL | `ChartRepository` (named below). No condition is forked |
| Providers | `insights/application/chart_compare_providers.dart` (`chartCompareSettingProvider`, `compareOptionsProvider(ChartId, code)`, `chartCompareProvider((ChartId, code, CompareBasis))`, all `autoDispose`) |

### 2.2 Period algebra (BR-CHT-01/02)
```dart
enum CompareBasis { previous, average, lastYear }

/// The compared period(s) for [r] on [today]; null when the basis is not offered.
CompareTarget? compareTarget(CompareBasis b, ResolvedChartPeriod r, CivilDate today,
    PaydaySchedule s, {required CivilDate? firstDataDay});
final class CompareTarget { final List<ChartPeriod> periods; final bool capped; }  // average: 2–3 periods
```
"Open" = `r.period.from <= today <= r.period.to`; `elapsed = today − r.period.from + 1`. `cut(c)` = `ChartPeriod(c.from, min(c.from + elapsed − 1, c.to))` when open, else `c`.

| Basis | Periods | Offered when |
|---|---|---|
| previous | `[r.previous]` (already cut by `resolveAll`) | the compare result has ≥ 1 counted spend item in C in this currency (evaluated from the query it runs anyway) |
| average | P a single cycle (`kind == cycle`) → the 3 cycles before it via `schedule.before`. P a calendar month (`kind == month`) → the 3 calendar months before it. Keep those with `firstDataDay <= c.from` (same rule and `ChartThresholds.averageMin/MaxCycles` as `monthVsAverage`), each `cut` | P is one cycle or one calendar month **and** ≥ 2 counted periods (EC-87). Label count = number counted |
| lastYear | cycle P: `cycleNamed(s, label.year − 1, label.month)` where `label = cycleLabelMonth(P.from)` (D-82, uses that time's payday era). Calendar month: same month, year − 1. Anything else: `from − 1y`, `to − 1y` (29 Feb → 28 Feb). Then `cut` | `firstDataDay <= C.from` (OQ-23) **and** C ≠ `r.previousFull`/`r.previous` dates (this year, last 12 months: hidden, UX-D-19) **and** `cycleNamed` found a cycle (an era change can skip a name) |

`cycleNamed` moves from `ask/domain/ask_period.dart` (`_cycleNamed`, private) to `packages/zaghlol_domain/lib/budget/cycle_label.dart` as public `Cycle? cycleNamed(PaydaySchedule s, int year, int month)`, and Ask keeps using it. EC-86 (payday changed between the periods) holds because each period comes from `PaydaySchedule` and only the elapsed-day count is carried across.

### 2.3 SQL (repository methods; reuse, no fork)
| Chart | P side | C side | New code |
|---|---|---|---|
| Categories | `categoryDonut(P)` slices (memo shared with the chart) | `categoryTotals(c)` per period (`_byCategory`, positive only, `''` = uncategorised) | none |
| Top places | `merchantTotals(P, f)` | `merchantTotals(c, f)` | `merchantTotals(ChartPeriod, ChartFilter, {String? categoryId, bool uncategorised = false})` → full `_rankedMerchants` list (key, name, sum, count), memoized. `topMerchants` / `otherMerchants` become thin wrappers over it |
| Cards & wallets | `cardsSplit(P)` | `cardsSplit(c)` (not-enough → empty) | none |

`_rankedMerchants` gains one parameter, `{String value = _netSpend}`. The default keeps every existing caller byte-for-byte the same. The category-scoped call (§3) passes `_catValue`.

**EC-90 (currency only in C).** `chartsCurrenciesProvider` becomes `currenciesWithActivity(P) ∪ currenciesWithActivity(r.previous)`, sorted as today, and its S-20 cards show their existing empty state for P. A currency that appears only in an average or last-year period is not offered (stated limitation, §9 #7). This adds one memoized `DISTINCT` query on `ix_txn_currency_time`.

### 2.4 Money maths (`compare_rules.dart`)
```dart
int changeBp(int now, int then);                   // == deltaBp; then == 0 → throws (callers branch first)
int meanMinor(int sum, int n);                     // roundDiv(sum, n, halfAwayFromZero), n ≥ 1 (BR-CHT-03)
enum CompareTrend { up, down, same, isNew, gone }
({CompareTrend trend, int? bp}) compareChange(int now, int then);
List<CompareGroup> groupForCompare(Map<String, int> now, Map<String, int> then,
    {required int maxGroups});                      // ids: '' = uncategorised; Other has id null
CompareHeadline headline(List<CompareGroup> groups,
    {int minBp = 1000, int minTotalPermille = 10}); // BR-CHT-05, A-82
```
- **Inputs.** Each side is a map id → minor > 0. A side ≤ 0 is absent (0). **Average:** per item, `meanMinor(Σ over counted periods, n)`. "Other" and the total are sums of the item means, so the bars add up.
- **Change (BR-CHT-04).** `then == 0 && now > 0` → `isNew`, no %. `now == 0 && then > 0` → `gone`, −10000 bp. Both 0 → the item is not listed. Otherwise `bp = changeBp(now, then)` (BigInt, half away from zero, same as `deltaBp`). `bp == 0` → `same`. **Tiny base:** `|bp| ≥ 100000` (≥ 1,000 %) is shown as `isNew` (a 1,000 %+ number is noise). Display rounds bp to a whole % with the existing percent formatter. `chart_rules.deltaBp` becomes a one-line forwarder to `changeBp` (one implementation, no behaviour change).
- **Grouping (FR-CHT-10, UX-D-28).** Rank P items by `now` desc (tie: id). Then add C-only items by `then` desc (tie: id). The first `maxGroups` are shown and the rest fold into Other on **both** sides (same id set, so the periods can't disagree). `maxGroups = min(6, floor(plotWidth / 48dp))`. For Top places, also `≤ topMerchantsLimitFor(entitlement)` (Free 5, FR-CHT-02).
- **What changed most (BR-CHT-05, UX-D-20).** Candidates are the drawn named groups, never Other (uncategorised can win). Pick the largest `|now − then|`, tie by larger `now`, then id. It qualifies when (`isNew` or `|bp| ≥ minBp`) **and** `|Δ| × 1000 ≥ minTotalPermille × max(totalNow, totalThen)`. The `max` keeps EC-84/85 sane when P's total is tiny or 0 (refines A-82, §9 #6). If nothing qualifies → `flat`, no button.
- **Rest sentence.** `restΔ = Σ(now − then)` over every group except the winner (Other included), classified with the same two thresholds against `restThen` → up / down / close.

## 3. Category page read model (D-111, S-29)

### 3.1 Contract
```dart
Future<void> openCategoryPage(BuildContext context, {
  required String? categoryId,          // null = uncategorised; Other never calls this
  required String code,                 // ISO currency of the page
  required ChartPeriodSelection selection, // the chart period at tap time (A-86); has ==, used as family key
});
```
The page is pushed on the caller's navigator, like `openChartDetail`, and back restores the source. Providers are `categoryPageProvider(CategoryPageKey(code, categoryId, selection))`, `autoDispose`, and resolve the selection against `todayProvider` and `paydayScheduleProvider`. **There is no card filter:** Charts have none as built (`_contextLine` always says `commonCardFilterAll`, and providers pass no `accountIds`). The subtitle's card line is dropped (§9 #1).

### 3.2 Figures
| Figure | Rule | Source |
|---|---|---|
| This period, count | the category's `CategorySlice` of `categoryDonut(P, f)` (`amount`, `count`). Same value as the donut and Categories tab (FR-CHT-13) | existing memo |
| Share | `slice.shareBp` | existing |
| Left of budget (BR-CHT-07) | only when P is one cycle (`resolved.isCycle`) and the category has a budget in `code`: `evaluateBudget(spec, cycleTotals, carry: rolloverCarries(...)[spec.id]).remaining`. **Single source:** extract `budgetProgressFor(ref, Cycle) → Map<(String categoryId, Currency), BudgetProgress>` from `budgetScreenDataProvider` (`budget_providers_ui.dart`). S-22 and S-29 both call it, so they show the same number, rollover included | `budget/presentation/budget_providers_ui.dart` |
| Average transaction (BR-CHT-06) | `meanMinor(slice.minor, slice.count)`; hidden when count = 0 | domain |
| Other currencies (FR-CHT-20) | for each other currency in `currenciesWithActivity(P)`, that currency's slice of the same id, if > 0 | existing |

**One value rule for "inside a category".** A category's slice is `Σ(amount − links)` over its rows, because `_byCategory` adds the cash cover back to the payment's category. `scopedSpend` (drill header) and `_rankedMerchants` subtract the cover, so they differ from the slice for cash-covered payments. Add `_catValue = '(t.amount_minor - $_linked)'`. Use it in `merchantTotals(categoryId: …)` and in `scopedSpend` **whenever `categoryId != null` and ≠ `sys:cash`**. Then places, the drill header and the page all equal the slice (FR-CHT-17 AC).

### 3.3 Six periods and the budget line (FR-CHT-16)
Move `categoryTrendProvider`'s body into `categoryTrendFor(repo, resolved, schedule, today, code, categoryId)` (same `savedBuckets` + per-bucket donut). The page and any remaining caller use it. Budget line = `categoryBudgets(id)[code]` (today's limit, no carry, A-81), drawn only when `resolved.bucketKind == cycle`. Slots before `firstDataDay`'s bucket are "no data".

### 3.4 Where it goes (FR-CHT-17, BR-CHT-09)
`merchantTotals(P, f, categoryId: id | uncategorised: true)` uses `_catValue`. Top 5 by sum, with `_rankedMerchants`'s existing ties. `noPlace` is one aggregate over the same `_spend` scope + category with `merchant_norm IS NULL AND merchant_raw IS NULL`. `other = slice − Σtop5 − noPlace`, shown only when > 0. That holds the "adds up" AC whenever no merchant group nets ≤ 0 (offsets larger than spend), which is tested. Rows grouped by the `merchant_raw` fallback (norm NULL) drill the same way as on the Top places chart today. `sys:cash` → no rows, the cash note (EC-94).

### 3.5 Tip (BR-CHT-10, UX §2.6): pure `categoryTip(...)` in `packages/zaghlol_domain/lib/charts/category_page_rules.dart`
```dart
CategoryTip? categoryTip({required bool uncategorised, required bool essential, required bool currentPeriod,
  required int sliceMinor, ({String key, int sum, int count})? topPlace, int? previousMinor});
```
The first rule that applies:
1. `topPlace` is named and `sum × 10000 ≥ 3300 × sliceMinor` → `bigPlace(shareBp = roundDiv(sum×10000, slice, half-away))`, plus `saving` when rule 2's condition holds.
2. not `essential` and `topPlace.count ≥ 8` → `placeCount + saving`, with `saving = roundDiv(topPlace.sum × 8, topPlace.count, halfAwayFromZero)`. That is "average × 2 × 4" with one rounding, so 760.00/16 → 380.00. Always "≈".
3. `previousMinor > 0` and `|changeBp(slice, previous)| ≥ 1000` → change line. `previous` = the same id in `previousDonutProvider` (P's `previous`, cut).
4. not `essential` and `currentPeriod` → the existing cut tip.

Uncategorised → its own line. Otherwise null (no card). `essential` = id ∈ `essentialCategoryIdsProvider`.

### 3.6 Edge cases
| Case | Rule |
|---|---|
| Custom (Gold) category, subcategory | page for that id only (EC-93). Works after Gold lapses, since the slice exists. The "set a budget" link opens S-23, which keeps its own gating |
| Archived ("deleted") category | categories are never hard-deleted. The page looks the name up over **all** category rows (new `categoryNameProvider(id)`, archived included), not `categoryRowsProvider` (that one hides archived and would fall back to «تانية») |
| Slice disappears while open (EC-89) | the page shows its Empty state; the title keeps the looked-up name |
| Other / folded slice | no entry point (no role, no chevron) |
| Budget in another currency (EC-95), non-cycle P | tile 2 = count, no line |

### 3.7 "All transactions" count = list rows (FR-CHT-19)
As built, the drill list (`TxnTypeFilter.expense` → `{expense, fee}`) shows other rows than the charts count: no external `transfer_out`, includes hidden-account rows (by design, `excluded_accounts_sql.dart`), any status, and a UTC range instead of the row's local day. Add `TxnListFilter.chartScope` (bool, drill-only, never a user chip). When set, the DAO query (`TxnQuery.countedSpendOnly`) adds the chart predicate from the **same** fragments: `accountCountsSql`, `isExternalSql`, `direction IN ('expense','fee','transfer_out')`, `status IN ('posted','pending')`, and the local-day bounds. `openChartDrill` sets it for every chart drill. Button count = `slice.count` = rows shown, tested on a fixture with hidden, internal, declined and external-transfer rows.

## 4. Ask from a chart (D-112)

### 4.1 Chip binding as data (`app/lib/features/ask/domain/chart_ask_chips.dart`)
```dart
enum ChartAskChip { paceDrivers, monthEndLeft, topSpendDay, topMerchants, compare, biggestExpense, savings }
const Map<ChartId, List<ChartAskChip>> chartAskChips = {
  ChartId.burnCurve:     [ChartAskChip.paceDrivers, ChartAskChip.monthEndLeft, ChartAskChip.topSpendDay],
  ChartId.categoryDonut: [ChartAskChip.topMerchants, ChartAskChip.compare, ChartAskChip.biggestExpense],
  ChartId.topMerchants:  [ChartAskChip.biggestExpense, ChartAskChip.compare, ChartAskChip.topSpendDay],
  ChartId.cashFlow:      [ChartAskChip.savings, ChartAskChip.compare, ChartAskChip.monthEndLeft],
};
```
| Chip | Intent | period / compareWith | Shown when |
|---|---|---|---|
| paceDrivers | `paceDrivers` | current cycle (fixed) | `resolved.isCurrentCycle` |
| monthEndLeft | `monthEndLeft` | none | `isCurrentCycle` && `askForecastEnabledProvider` |
| topSpendDay, topMerchants, biggestExpense, savings | same name | `resolved.period` | always |
| compare | `comparePeriods` | `resolved.period` / `resolved.previous` (the chart's own cut) | always |

The chip row also needs the chart's provider to be `ChartReady`. The pace label (`chatChartChipPaceFaster` / `…PaceHow`) reads `paceProvider(code)`. "Faster" means `paceState(...) == faster` (§4.3, the same function as the answer), so the label and the answer can't disagree.

### 4.2 Slot-carrying chips
`AskPeriod` can't express a calendar month, a rolling range or a custom range (its `month` resolves to the cycle, D-82). So chart chips carry a **resolved** `ChartPeriod`, not an `AskPeriod` (§9 #3):
```dart
final class ChartAskBinding {           // app, ask/domain; toString redacted
  final AskIntent intent; final ChartPeriod? period; final ChartPeriod? compareWith;
  final String currencyCode; final String? categoryId;  // categoryId: null in v1 (OOS-30)
}
// AskRequest becomes sealed: AskTextRequest(question) | AskChipRequest(chip, goalId) | AskBoundRequest(binding)
Future<void> AskChatController.sendBound(String label, ChartAskBinding b);   // label = user bubble only
Future<AskAnswer> AskEngine.askResolved(ChartAskBinding b);  // AskSlots(currencyCode, categoryId) + given periods
```
`AskEngine._answer` is split into resolution (`resolveAskPeriod`) and dispatch (`_dispatch(intent, slots, period, compareWith, …)`). `ask`, `askChip` and `askResolved` all end in `_dispatch`, so no intent logic is duplicated. Answer text must render any `ChartPeriod` (range form via the existing period formatter). The builder checks `ask_answer_text.dart` for cycle-only assumptions.

### 4.3 The three local intents
New `AskIntent` values are **appended at the end** (`paceDrivers, monthEndLeft, topSpendDay`), because the parser's tie-break uses `index`. Pure rules go in `packages/zaghlol_domain/lib/charts/ask_insight_rules.dart`. Each answer is one figure per currency, primary first (BR-CHT-13). Currencies = slot currency, else `currenciesWithActivity(period)`.

| Intent | Inputs (existing reads) | Rule | Empty / gated |
|---|---|---|---|
| `paceDrivers` | cycle `C = schedule.cycleOn(today)`, `e = elapsed`; `dailySpend(C)` → `spent = Σ first e days`; `overallBudget(cur)` (same basis as the hero pace, `paceProvider`); previous cycle cut to `e` days (`resolveAll` rule); `categoryTotals` of both cuts | With a budget: `ideal = roundDiv(budget × e, C.length, half-away)`, `bp = changeBp(spent, ideal)`. Without one: `bp = changeBp(spent, prevSpent)` (prev 0 and spent > 0 → up, delta = spent). `paceState`: `faster` if `bp ≥ +300`, `slower` if `bp ≤ −300`, else `onPace` (new tunable `paceBandBp = 300`, §9 #5). Drivers **only when faster**: categories with `Δ = now − prev > 0` that pass the A-82 test (`isNew` or ≥ 1000 bp, and `Δ × 100 ≥ spent`), top 2 by Δ (tie: id). None → `chatAnswerPaceNoDrivers`. FR-CHAT-08 example: 5,184 vs 4,800 → +800 bp → "about 8 %" | no spend in C in any currency → `AskNoDataAnswer(noTransactions)`. Period slot ignored: always the current cycle (BR-CHT-12) |
| `monthEndLeft` | `forecastProvider(ForecastKey(code))` (as `_tightest`) | `ForecastReady`: date = `view.lastDay`, amount = `view.result.days.last.left`, start = `view.startSource` + `view.start` (FR-FCST-05 keys). Sign → `left` / `short`. Always "≈". No payday → schedule day 1 → calendar month end (EC-78) | `!forecastEnabled()` → `_off` (unavailable). `noStart` / `nothingComing` → the existing forecast no-data reasons |
| `topSpendDay` | `dailySpend(P, f)` (chart counting, memo); `categoryTotals(day, f)` | Max over days with spend > 0. **Ties → the later day.** Category = max of that day's totals (tie: id); uncategorised uses its label | every day ≤ 0 → `noTransactions`. A day-kind period parsed from the cue word is dropped; default = `AskPeriod(month)` like other intents |

Copy fix: «وأغلبه على {category}» is false when the top category is < 50 % of the day. Use «وأكبر جزء منه على {category}» / "the biggest share on {category}" instead, with the same key (§9 #4). Roast mode: no roast variant. Poses per UX §3.3.

### 4.4 Privacy guarantee (FR-CHAT-07)
- **Where it holds:** `AskChatController._answer` becomes a `switch` on the sealed `AskRequest`. Only `AskTextRequest` can reach `_answerOnline` / `LlmAskFlow.ask(String)`. `AskBoundRequest` carries no question text and goes straight to `AskEngine.askResolved`. The guarantee is structural, not a runtime flag check.
- **The new intents never feed the online helper:** they are not added to the LLM plan catalogue (`plan_executor.dart`), to facts, or to masks. Typed versions go through `LlmAskFlow`, which answers locally first (`local(question)` is not a fallback → `AskLlmLocal`, no send).
- **Tests (in the C4 task):**
  1. Controller test: `askLlm` flag ON and consent granted. `llmAskFlowProvider` is overridden by a fake whose `ask` fails the test. `sendBound` runs for every row of `chartAskChips` × every period kind. The fake is never called, and `askQuotaSnapshotProvider` is never invalidated or read.
  2. Widget test on S-21 with the app's HTTP client replaced by a recording spy. Tapping every chip records **0 requests** (the FR-CHAT-07 AC).
  3. Grammar → flow test: the three typed questions (ar, en, MSA, Arabic-Indic digits) with a fake transport produce `AskLlmLocal` and 0 sends.

### 4.5 Opening Ask over the chart (PO answer 3)
`openAskFromChart(BuildContext, ChartAskBinding, String label)` in `ask/presentation/ask_route.dart` pushes `AskScreen(showBack: true)` on the same navigator as S-21 (bottom bar stays). After the first frame it calls `ref.read(askChatProvider.notifier).sendBound(...)`. `askChatProvider` is the app-wide notifier, so it is **one session**: the tab's chat shows the same bubbles. Back pops to S-21. If `thinking`, the chips are disabled, so no second question starts. **Builder check:** two `AskScreen`s are mounted at once (the tab root stays alive). `askConsentHostProvider` and any screen-owned controllers must attach and detach per instance without the pushed one stealing the tab's host. A widget test opens, answers, pops and then types on the tab.

### 4.6 Grammar (`ask_grammar.dart`, data only; `ask_parser.dart` gets one generic step)
New cue lists (folded as today):

| Intent | Cues (weight) |
|---|---|
| `monthEndLeft` | هيفضل 110, هيفضلي 110, هيتبقى 110, هيبقى معايا 110, سيتبقى 110, اخر الشهر 40, نهايه الشهر 40, لحد القبض 40, will i have 110, will be left 110, end of the month 60, month end 60 |
| `topSpendDay` | اكتر يوم 150, اكثر يوم 150, اغلى يوم 150, اعلى يوم 140, صرفت فيه اكتر 120, اليوم اللي صرفت فيه 120, اليوم الذي 80, which day 110, what day 100, biggest day 150, most expensive day 150, highest spending day 150 |
| `paceDrivers` | ماشي اسرع 150, اسرع 100, ماشي ازاي 110, سرعه الصرف 130, معدل الصرف 130, وتيره 110, pace 110, faster 100, spending faster 150, burn rate 130, ليه 15, why 15 |

**Precedence fix (data):** `const Map<AskIntent, Set<AskIntent>> intentSuppresses = {monthEndLeft: {accountBalance, spend}, topSpendDay: {spend, topMerchants, biggestExpense}, paceDrivers: {spend, comparePeriods}}`. After scoring, an intent with score ≥ 100 zeroes the scores of the intents it suppresses, then the existing margin rule runs. This is why «هيفضل معايا كام آخر الشهر» (monthEndLeft 150 vs accountBalance 95) and «إيه أكتر يوم صرفت فيه» (topSpendDay 150 vs spend 70 + a "day" period) now resolve correctly.

**Regression phrases (must keep today's intent; the whole existing grammar suite stays green):**
«معايا كام في حسابي؟», «رصيدي كام», «عندي كام في CIB», "how much do I have" → `accountBalance`. «فاضل كام في الميزانية», «اقدر اصرف كام النهارده», "how much is left in my budget" → `budgetRemaining`. «صرفت كام النهارده», «صرفت كام امبارح» → `spend` (day). «أكتر محل صرفت فيه», "top merchants this month" → `topMerchants`. «إيه أكبر حاجة صرفتها» → `biggestExpense`. «أضيق يوم», «إيه أصعب يوم جاي» → `tightestDay`. «صرفت أكتر من الشهر اللي فات؟» → `comparePeriods`. «فاضل كام للهدف» → `goalLeft`.
**New expected:** the three FR-CHAT-11 phrases, «ماشي إزاي الشهر ده», "why am I spending faster", "which day did I spend the most last month" (period month −1), «إيه أكتر يوم صرفت فيه في أكتوبر», each also with Arabic-Indic digits where a number appears.

## 5. Empty state (D-113, C-45)
- **Have/need:** `ChartNotEnoughData(reason, have, need)` as built, **no type change**. Unit from reason (BR-CHT-14): `tooFewTransactions` → transactions, `tooFewCycles` / `tooFewSnapshots` → months, `tooFewMerchants` → places. `noData` / `noIncome` → no bar. Progress = `min(have, need) / need`, drawn from ints.
- **One fix:** `personalInflationIndex` reports `have = merchants.length` (all merchants), but the rule needs merchants seen in ≥ 2 months. The bar could read "3 of 3" while the chart stays locked. `have` becomes the number of repeating merchants (`personalInflation` exposes it, `inflationRepeatingMerchants(points)`). The wrong "months" line for this reason becomes `insightsThinNeedPlaces`.
- **Per chart:** cash flow, categories, burn, top places, installments, subscriptions, cards → `noData` only (shape, line, no bar). 50/30/20 → `noIncome` (no bar). Week pattern 10 transactions, vs average 2 months, net worth 2 snapshots (+ `current` line), inflation 3 places → bar.
- **Shapes as const data** (`insights/presentation/charts/chart_preview_shapes.dart`): `enum ChartPreviewShape { columns, ring, rows, line, grid }`, and `const Map<ChartId, ChartPreviewShape> chartPreviewShapeOf` with the 12 rows of UX §4.3 (v2 cards: saved months / in-out → columns, heatmap → grid, category rows → rows). Geometry is const lists in a unit box: columns `[0.45, 0.70, 0.55, 0.90, 0.60, 0.80]`; ring bp `[4500, 3000, 2500]`; rows `[1.0, 0.78, 0.56, 0.38]`; line `[(0,.75),(.2,.62),(.4,.66),(.6,.45),(.8,.38),(1,.2)]`; grid 28 tints from `{.25,.5,.75,1}`. One `CustomPainter` with `shouldRepaint => false`, `ExcludeSemantics`, **no AnimationController** (static in every motion setting). Only the progress bar may grow once (200 ms, none under reduce motion).
- `ChartThinState` gains optional `shape` and `progress` parameters. Call sites opt in, so untouched sites render as today.

## 6. Local gate (ADR-028, A-87)
`app/lib/features/insights/domain/charts_plus_gate.dart`: `abstract final class ChartsPlusGate { static const bool enabled = …; }`, read through `chartsPlusEnabledProvider` (overridable in tests). **Recommended: `false` on `main` until the verification task flips it to `true`**, so batches can merge half-built UI without users seeing it. When off: S-21 has no compare control, block, line or chip row (as today). Category taps keep today's behaviour (drill; the Categories tab keeps its selection, strip and trend card). The thin state shows no shape or progress. Not gated: the grammar and the three intents (correct local answers, no UI), the read-model fixes of §3.2/§3.7/§5 (they fix figures), and `chartsOpenToFree` stays the outer gate (a locked chart shows none of this). The old tab strip and trend card are deleted in a follow-up after the flip.

## 7. Performance
Rows to add to `performance-budgets.md` (the verification task adds them with the benchmarks):

| Item | Budget | Benchmark (host, CI) | Device |
|---|---|---|---|
| CHARTS-PLUS compare | compare result < 300 ms at 2 years / 10k rows, worst basis (average = 1 P + 3 C grouped queries; merchants included) | `charts_plus_benchmark_test` "compare average, categories / merchants / cards" < 150 ms each | open S-21 Categories, switch all three bases, profile mode |
| CHARTS-PLUS category page | header in the first frame (from route args); all sections < 300 ms at 10k rows (slice memo hit + 6 trend buckets + 2 place queries + budget progress) | same file, "category page, cold memo" < 300 ms; widget pump first frame < 1 s incl. harness | open S-29 from Overview, profile mode |
| CHARTS-PLUS Ask intents | each answer < 100 ms at 10k rows (`paceDrivers`: 2 daily + 2 category queries; `topSpendDay` on a 5-year custom range: 1 daily + 1 category query; `monthEndLeft`: forecast < 50 ms as built) | same file, one test per intent | tap each chip, profile mode |

- **Indexes:** none new. Every new query goes through `_base` (`currency = ? AND occurred_at` range → `ix_txn_currency_time`). Category scope can use `ix_txn_category_time`. The benchmark asserts with `EXPLAIN QUERY PLAN` that the new methods use one of those two and never `SCAN transactions`.
- **Caching / invalidation:** everything goes through `ChartRepository._memo`, which is dropped on `cycleDataVersion` bumps (after `TransactionsChanged`) and on category/account edits (`watchEdits`; covers hidden-account toggles, EC-88). Budgets are read live (`categoryBudgets`, `budgetProgressFor`), so they never go stale. The new families are `autoDispose`, so family keys don't pile up. The compare control's availability uses `firstDataDay` (memo) and the previous-period query that the "previous" option runs anyway.

## 8. Risks and rules for builders
| Rule / risk | Handling |
|---|---|
| Money | integer minor units, one currency per figure; means and savings via `roundDiv(…, halfAwayFromZero)`; % via `changeBp` (BigInt). No `double`, not even for bar heights' inputs (scale in the painter only) |
| Hide amounts (D-67, EC-91) | every new amount through `chartMoney` / `a11yAmounts`; % and counts stay; chip answers use the Ask views' existing masking |
| Hidden accounts (D-101, EC-88) | no new SQL outside `_spend` / `_base`; tests: a row on an account marked «مش بتاعي» leaves P, every C basis, the page, places, the drill list (chartScope) and the three intents |
| Logs | no amounts, names, merchants, category ids or question text in `diag_log` / errors; `ChartAskBinding`, `AskBoundRequest` and the new answer types redact `toString` |
| Ask privacy | §4.4; the C4 reviewer reads `_answer`'s switch and the three tests |
| Pace label vs answer | both read `paceState` (§4.3) |
| Two AskScreens mounted | §4.5 check |
| `AskIntent` order | append only; exhaustive switches (answer text, follow-up chips) are found by the compiler |
| Drill change (§3.7) | touches the transactions list query; the user-visible Transactions tab never sets `chartScope` (test) |
| Goldens that will change | `test/goldens/chart_detail_*` (compare replaces the donut, chip row, explainer hidden while thin), `test/goldens/charts_*`, `charts_6months_*`, `gold_charts_*` (thin cards gain shape and progress), `insights_v2_categories(_hidden)_*` (strip and trend card removed, after the gate flip), `insights_v2_trends*` and `insights_v2_overview*` only where a thin state shows. `test/features/ask/presentation/goldens/ask_*` stay unchanged (the pushed variant gets **new** goldens). Regenerate only in the UI task that causes the change, in ar/en × light/True Black, 100/130 % |

## 9. Changes to the approved requirements and design (PO to confirm)
| # | Change | Why |
|---|---|---|
| 1 | **No card filter on compare or S-29.** FR-CHT-09/14 and UX §2.2 #3 mention one; Charts have none as built | nothing to follow; the contract can gain `accountIds` when Charts do |
| 2 | **FR-CHT-19 needs a drill change** (§3.7): chart drills list only the rows the chart counts | today's list shows hidden-account and non-posted rows and leaves out external transfers, so "count = rows" can't hold |
| 3 | **BR-CHT-11:** chips carry a resolved `ChartPeriod`, not an `AskPeriod` | `AskPeriod` can't express calendar months, rolling or custom ranges |
| 4 | **topSpendDay copy:** «وأكبر جزء منه على» instead of «وأغلبه على» (same key) | "mostly" is false below 50 % |
| 5 | **"On pace" band ±3 %** for `paceDrivers` and the pace chip label | otherwise a 0.1 % difference reads as "faster" |
| 6 | **A-82 base = max(this total, compared total)**; changes ≥ 1,000 % show as "new" | EC-84/85 (P total 0 or tiny); a 4-digit % is noise |
| 7 | **EC-90 covered for "previous" only:** the currency list adds the previous period's currencies, not the average or last-year periods' | one cheap query; the rest is rare |
| 8 | Inside a category the drill header uses the donut's value (cash cover added back), so header = slice = places (§3.2) | they disagree today for cash-covered payments |

## 10. Suggested tasks (for the planner)
| # | Lane | Task | Class | Depends on |
|---|---|---|---|---|
| 1 | domain | `charts/compare_rules.dart`, `changeBp` + `deltaBp` forwarder, `cycleNamed` move; unit + property tests (grouping identity, Other consistency, changed-most never Other) | C3 | — |
| 2 | domain | `charts/category_page_rules.dart` (`categoryTip`, mean) + `charts/ask_insight_rules.dart` (`paceState`, drivers, top day) | C3 | — |
| 3 | app data | compare periods (§2.2) + `merchantTotals` / `_rankedMerchants(value:)` + currency union + compare providers + setting key | C3 | 1 |
| 4 | app data | S-29 read model: `_catValue` rule incl. `scopedSpend`, places + noPlace, `budgetProgressFor` extraction (S-22 must stay identical: golden + test), `categoryTrendFor`, `categoryNameProvider`, inflation `have` fix | C3 | 2 |
| 5 | app data | drill `chartScope` (§3.7) in `TxnListFilter` / DAO + count = rows tests | C3 | — |
| 6 | parsing | 3 `AskIntent` values, cues, `intentSuppresses`, regression + new phrase tests | C3 | — |
| 7 | app core (Ask) | `AskEngine` dispatch split + `askResolved` + 3 intents + answer models and views | C3 | 2, 6 |
| 8 | app core (Ask) | sealed `AskRequest`, `sendBound`, `chartAskChips` data, `openAskFromChart` + `AskScreen(showBack)`, two-screen check, **privacy tests §4.4** | C4 | 7 |
| 9 | UI | C-45 shapes + progress, all thin-state call sites, S-21 explainer hidden while thin | C2 | ARB |
| 10 | UI | C-42/C-43 compare on S-21 (painter, tooltip band, legend, control, line, next-step buttons) | C3 | 3, ARB |
| 11 | UI | S-29 page + entry points (DonutRows, slices, Overview, Categories tab, compare button), gated | C2 | 4, 5, ARB |
| 12 | UI | C-44 chip row on S-21 (pace label from `paceState`) | C2 | 8, ARB |
| 13 | docs / ARB | 55 keys ar + en (+ §9 #4 wording), copy review of the saving and pace lines; `requirements.md` pointer rows; redraw the three mockups (PO answer 6) | C1 (ARB) + Docs | — (before 9–12) |
| 14 | verification | goldens, integration (chip → 0 requests, hidden-account fixture end to end), `charts_plus_benchmark_test` + budget rows, flip `ChartsPlusGate` | C2 | all |

Three batches: {1, 2, 5, 6, 13} → {3, 4, 7, 9} → {8, 10, 11, 12} + 14.
