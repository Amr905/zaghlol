# CHARTS-PLUS mockups (T-411)

Redrawn from the approved design `../../charts-plus-ux.md` (PO answers, sections 1-4, 7, 8), replacing the first sketches in `source/*.dc.html` (kept as history). Mint Fresh and True Black tokens, IBM Plex Sans Arabic, Arabic-Indic digits in Arabic. Source: `../source/s_charts_plus.py` + `charts_plus.css` (renderer note in `../source/README.md`: needs `playwright-core`). All names and amounts are samples.

Sample world: today is 6 Dec 2026, day 12 of the budget month "ديسمبر" (25 Nov - 24 Dec). Dec total 5,184 EGP = the burn-rate "spent"; Nov same 12 days 4,705 (so "spent EGP 479 less last month"); ideal pace 12,000 / 30 x 12 = 4,800 (+8%). The category page shows the closed month "نوفمبر": Food 2,070 of a 6,677 total (31%), budget 2,500 (430 left), 24 transactions (average 86), Talabat 760 = 37%, 16 times, average 47.50, so the tip's saving is 47.50 x 2 x 4 = 380. Places add up to 2,070 and 24.

| File (`cplus-`...) | Shows |
|---|---|
| `01-s21-categories-compare-ar-light`, `-ar-dark`, `-en-light` | S-21 Categories with compare: control, tooltip band, columns, legend + open-period note, Zaghlol line + button, chip row, rows, explainer |
| `02-s29-category-page-ar-light`, `-ar-dark`, `-en-light`, `02-...-hidden-amounts-ar-light` | S-29: other-currency row, three tiles, six months + dashed budget line + note, places, tip, all-transactions button. Hidden variant shows `****` with the currency kept |
| `03-s21-burn-rate-chips-ar-light`, `-ar-dark`, `-en-light` | S-21 Burn rate with the three-chip row (pace is faster, so the "why faster" chip) |
| `04-s50-ask-from-chip-ar-light`, `-ar-dark`, `-en-light` | S-50 pushed over S-21 after tapping the first chip: back button, chip text as user bubble, local answer, bottom bar stays |
| `05-s21-not-enough-ar-light`, `-ar-dark`, `-en-light` | C-45 on S-21 (week pattern): grid preview, Zaghlol line, 6 of 10 progress; no explainer, no chips |
| `06-not-enough-cards-ar-light` | C-45 as list cards with the columns, line and grid shapes, each with its own unit (2 months, 3 places, 10 transactions) |

## UX section 8, row by row
1. Segment «نفس الشهر من سنة» (EN "Same month last year"): ticked, 01.
2. Real period names in control and legend («الشهر اللي فات», ديسمبر / نوفمبر): ticked, 01.
3. Selected group = mint `primaryContainer` column (`#D7F3E5` / `#2A2A2A`), no apricot on bars: ticked, 01.
4. Earlier bar at the start edge of each pair (right in Arabic, left in English): ticked, 01 ar and en.
5. Ghost = empty dashed `textMuted` outline (`#4D695C` / `#A8A8A8`): ticked, 01 light and dark.
6. No pin / share buttons; explainer stays as the bubble at the bottom: ticked, 01 and 03.
7. No mascot on the S-21 compare line, chat icon on the chip label, one real 40 dp professor on the S-29 tip: ticked, 01, 02. (The S-21 explainer holds the one mascot of the screen; the S-50 answer holds Zaghlol.)
8. Chips 48 dp: ticked, 01, 03.
9. Label «اسأل زغلول عن الرسم ده»: ticked, 01, 03.
10. Currency on every tile, «صرفت», «متوسط الحركة», tile 2 «فاضل في الميزانية»: ticked, 02.
11. Title «الأكل على آخر ست شهور», note says today's budget on every month, this month in full colour: ticked, 02.
12. Places (طلبات, ماكدونالدز...) with counts, «تانية», «من غير اسم مكان»: ticked, 02.
13. Tip with «≈» and the 47.50 x 2 x 4 rule: ticked, 02.
14. Button «شوف كل حركات الأكل (٢٤)»: ticked, 02.
15. Pace page is the existing Burn rate S-21 with only the chip row added: ticked, 03.
16. Empty state with the chart's own rule and unit (10 transactions, 2 months, 3 places): ticked, 05 and 06.
17. RTL + LTR, light + True Black: ticked (Arabic light, Arabic True Black, English light for every artboard; hide amounts for S-29).

Other checks: spending never red; no shadows in True Black; tooltip sits in a band above the bars; budget line dashed ink (white in True Black); the "changed most" item is Bills (+285), selected on open.

## Drawn differently from the document
- The not-enough card uses the `professor` pose at 40 dp because no "thinking" pose exists among the mockup assets.
- Preview shapes: only grid, columns and line are drawn (ring and rows are not needed for the chosen charts). The shapes are mirrored in Arabic.
- The tooltip text uses «الفواتير» (with the article) like the line and button, one name per screen.
- In the hidden-amounts S-29 the month values under the bars show `****` without a currency (space); the budget label, tiles, places, tip and the USD row keep the currency.
- Burn-rate chart is a stand-in drawing of the existing pace chart (spend line, dashed apricot ideal line, today dot), not a screenshot of the app.
