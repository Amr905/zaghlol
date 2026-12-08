# Real-screen verification of Plan ahead (M10) and Charts plus (M11) — 2026-12-08

The PO reported that the new features "are not implemented correctly". The Lead verified them two ways:

- **Real app on the Android emulator:** `device-flows.yml` explorer (all slices) on `main` e51813ef; screenshots on the `device-shots` branch under `e51813ef…/`.
- **Real-screen tour:** `app/test/tool/verify_tour_test.dart` + `verify_story.dart` (branch `verify/real-screens`, tag `design_shot`): the real app shell, one real encrypted database built through the app's repositories and SMS ingestion (synthetic SMS), real fonts, every new screen reached by tapping, 139 shots in `ar`/`en`, light/True Black, hide-amounts. Run: `DESIGN_SHOTS=1 flutter test --tags design_shot test/tool/verify_tour_test.dart` → `app/build/verify_shots/`.

Figures checked by hand against the seed were all correct (Home hero, goal saved / per-payday need, fees total, S-29 tiles and places, compare values for every basis, forecast low point = Ask month end = Ask tightest day, Ask pace / top day / goal left / fees, November recap, hide-amounts on Home, S-29 and S-21).

## Defects found → fix task

| # | Defect | Where | Task |
|---|---|---|---|
| 1 | Row-chart bars have no fill (Top places, Budget, month vs average, Cards & wallets) — also on the emulator | `chart_bodies.dart` ~1062 | T-425 |
| 2 | Overdue bill shown as "in 26 days" in Overview Coming up; missing from the Home strip | `overview_models.dart` ~97 | T-427 |
| 3 | Monthly recaps row on "All charts" instead of the foot of Trends (UX §11.2) | `charts_screen.dart:181` | T-426 |
| 4 | Recap viewer under the tab bar; the Add button covers its footer | `recap_open.dart` | T-426 |
| 5 | «جولد» (the paid tier) used for the metal; tier badge on a gold goal | `goals_screen.dart` ~389 | T-428 |
| 6 | Western digit on Arabic S-26 «متوسط آخر 3 شهور» | `forecast_screen.dart` ~598 | T-427 |
| 7 | "Biggest expense" answer says «عند الإجمالي» for a row with no place | `ask_answer_text.dart` ~200 | T-429 |
| 8 | Transfers into a savings goal ranked as a place, with shopping advice | place queries | T-431 |
| 9 | Fee rows from SMS get no category; NBE own-ATM fee typed "another bank" | ingestion | T-434 |
| 10 | Goal target date without its year | `goal_detail_screen.dart` ~266 | T-428 |
| 11 | Home stacks four prompts (UX-D-09) | `home_mascot_slot.dart` ~151 | T-430 |
| 12 | S-49 edit sheet pre-fills Western digits without grouping, currency twice | `goal_form_sheet.dart` ~107 | T-428 |
| 13 | Chart question chips cut their text (emulator) | `chart_ask_row.dart` | T-425 |
| 14 | Compare tooltip prints only the currency for a "new" item | compare | T-425 |
| 15 | Compare axis labels break inside words | compare | T-425 |
| 16 | «تانية» used for uncategorised and for the "Other" group | category lists | T-425 |
| 17 | S-26 money sign «≈ −ج.م ٨٬٠٠٠»; English one-letter weekdays | `forecast_screen.dart` | T-427 |
| 18 | ISO code in Arabic Ask answers («بالـEGP»); «≈ … تقريبًا» | Ask text | T-429 |
| 19 | S-29 budget label overlaps a bar value | `category_page_bars.dart` | T-430 |
| 20 | Archived goal shows "on track"; Home feed merchant names in lower case; streak card tap does nothing | goals / Home | T-428, T-430, T-426 |

Test-only effects (not defects): arrow glyph boxes (the bundled font has no arrow; the phone's system font draws it); "4 accounts need review" (test accounts inserted without the review mark).

## Lead decisions taken on the PO's delegation (2026-12-08)

Recorded in the decisions doc (https://claude.ai/artifact/KSzvA8QMJdRpnbZ6rXkHen) and `docs/workflow/PO_DECISIONS.md`: CSV = transactions only (T-432); "Mark as a fee" moves to Fees and restores (T-434); goal alerts built (T-423); emulator explorer covers the new screens (T-433); recap share stays amounts-free; pace answer shows the compared dates (T-429); no dedicated goal placeholder; compare zero-side lines (T-425); a category's "left" answered locally (T-429); «٪» in Arabic digits (T-424); "Set budget" jumps to the category and other-currency budget shows the count tile (T-430).
