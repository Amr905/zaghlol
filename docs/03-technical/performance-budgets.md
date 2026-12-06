# Performance budgets (T-173, NFR-PERF-01..06)

All timing assertions are tagged `benchmark`, are excluded from normal runs
(`--exclude-tags golden,benchmark`, `dart test --exclude-tags benchmark`) and run
serially in app-ci's `perf` job (`-j 1`); numbers are printed in the log and the
job summary. Run locally: `cd app && flutter test --tags benchmark --concurrency=1`
and `cd packages/zaghlol_parsing && dart test --tags benchmark -j 1`.

| NFR | Budget | Benchmark (host, CI-enforced) | Device check |
|-----|--------|-------------------------------|--------------|
| PERF-01 parse | < 10 ms/message | `parsing_pipeline_test` "benchmark: mean parse time" (2 ms), `generic_parser_test` (10 ms), `registry_lint_test` per-message, `capture_guard_test` performance group, `registry_loader_test` (150 ms for 80 institutions), categorizer p95 25 ms | Reference mid-range Android (2023 Samsung A-series): record in release notes |
| PERF-03 scan | 10,000 SMS < 60 s, first progress < 10 s | `inbox_scan_benchmark_test`, `ingest_benchmark_test` | same device, real inbox size |
| PERF-04 charts | < 300 ms, 2 years of data | `chart_benchmark_test` (each chart query < 100 ms on 10k rows; T-188 adds the selectable ranges: last 6 months weekly, last 12 months monthly, 2-year custom) | profile-mode frame timing, 60 fps scroll |
| PERF-05 voice | < 2 s after speech ends | `voice_parser_test` budget + hostile (parse portion only) | on-device speech_to_text latency, manual |
| Search (FR-TXN-01) | p95 < 200 ms on 50k rows | `transactions_search_benchmark_test`, `core/db/fts_benchmark_test` | db-platform emulator jobs |
| PLAN-AHEAD Home | first frame unchanged: strip, streak card and recap banner read their own cached providers after the first frame (plan-ahead.md section 6) | `plan_ahead_benchmark_test` "Home first frame with strip, streak card and banner" (< 1.5 s for the whole widget pump incl. harness; host 130-220 ms) | profile-mode frame timing on the reference device, Home with all three present |
| PLAN-AHEAD forecast | build < 50 ms for 35 days; S-26 open < 300 ms at 50k rows | `forecast_benchmark_test` (repository, 50k rows, < 50 ms, T-388); `plan_ahead_benchmark_test` "forecast build, 35 days with 120 dues" (< 50 ms, host < 1 ms) and "forecast screen, 35 days, first frame" (< 1 s widget pump, host 95-140 ms) | open S-26 in profile mode on the reference device with a 50k-row database |
| PLAN-AHEAD recap | one pass over the period, once per period | `plan_ahead_benchmark_test` "recap build, a full month of 3,000 rows" (< 1 s on an encrypted db, host 25-47 ms) | build on the reference device after a month rollover |
| PLAN-AHEAD goals | goals list and the set-aside figure scale to 50 goals | `plan_ahead_benchmark_test` "goals, 50 goals": list first frame (< 1.5 s widget pump, host 180-480 ms) and `setAsideByCurrency` over 50 goals with entries (< 200 ms, host about 1 ms) | scroll S-47 with 50 goals in profile mode |
| CHARTS-PLUS compare | compare result < 300 ms at 2 years / 10k rows, worst basis (average = 1 P + 3 C grouped queries) | `charts_plus_benchmark_test` "compare average, categories / merchants / cards" (< 150 ms each, host 30-45 ms) and "compare, every basis of Categories" (< 300 ms, host 60-70 ms) | open S-21 Categories, switch all three bases, profile mode |
| CHARTS-PLUS category page | header in the first frame (layout and back button; the title waits for the category rows, which Charts has loaded); all sections < 300 ms at 10k rows | same file, "category page, cold memo, all sections" (< 300 ms, host 65-85 ms) and "category page first frame" (< 1 s widget pump incl. harness, median of 5, host 200-290 ms) | open S-29 from Overview, profile mode |
| CHARTS-PLUS Ask intents | each answer < 100 ms at 10k rows | same file, "paceDrivers", "topSpendDay, 5-year custom range", "monthEndLeft" (< 100 ms each, host 30-50 ms) | tap each chip, profile mode |
| PERF-02 cold start | < 2 s to home | not host-measurable | Manual: `flutter run --profile --trace-startup` / `adb shell am start -W` on the reference device, median of 5 cold starts |
| PERF-06 battery | < 1 %/day attributable | not host-measurable | Manual 24 h check: `adb shell dumpsys batterystats` attributed to the app, capture on, screen off |

The CHARTS-PLUS gates (T-421) run cold (a fresh container, so a fresh chart memo) and use the 6th fastest of 7 runs after a warm-up; the first-frame gate is the median of 5 pumps after one warm-up pump. The same file runs `EXPLAIN QUERY PLAN` on the statements the repository actually EXECUTED (captured from the drift executor while the compare, category page and Ask intents run, FU-541): no plain table scan of `transactions`, and every period-bounded statement does a `SEARCH` through `ix_txn_currency_time` or `ix_txn_category_time`. The cash-cover CTE (`cash_ev`, in every chart statement) and the cash-pool probe walk an index over the whole cash ledger by design (9 index scans of 16 distinct statements); they are older than CHARTS-PLUS and inside the numbers above.

The PLAN-AHEAD gates (T-401) are the 6th fastest of 7 runs after a warm-up, and the widget-pump gates are wide (about 8x the host numbers) because they include the test harness and run on shared GitHub runners; they catch a regression of an order of magnitude, not a 10 % drift. The numbers above are from a dev box and indicative only.

Budgets in the tests are deliberately a small multiple over measured host
numbers (the dev-box numbers are printed); a regression of more than 10 % over a
documented budget is a review finding, and a budget is only raised with a note
here.
