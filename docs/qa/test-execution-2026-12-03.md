# QA round 3 — test execution, 3 Dec 2026

Target: `main` @ `f5635068` (merge of PR #159, batch 103), 367 commits after the 26 Nov QA batch (`c7c12a34`).
Focus: what changed since 26 Nov, mainly the online helper (ASK-LLM, T-326…T-350, T-364…T-368), automatic categories (LLM-CATEGORISE, T-325, T-329, T-354…T-363), "not mine" accounts (T-373), Bank fees (T-374), foreign-currency conversion at ingest (T-375/T-376) and the Gold offer (T-370).
New tests were written from the SRS and PO decisions, not from the code. Synthetic data only.

## Results

| Suite | Where | Result |
|---|---|---|
| App unit and widget tests (`flutter test --exclude-tags=golden`) | cloud workspace | **6,789 passed, 35 skipped, 0 failed** (goldens run only on CI) |
| `zaghlol_domain`, `zaghlol_parsing`, `zaghlol_catalog` | cloud workspace | all passed except the new QA tests below |
| Backend `Zaghlol.Application.Tests` | cloud workspace | 1,557 passed, **1 failed** (BUG-025) |
| Backend `Zaghlol.LlmEval.Tests` | cloud workspace | 50 passed |
| Backend `Zaghlol.Contract.Tests` | cloud workspace | not run (need Docker); CI ran them green on 2 Dec |
| `device-flows` on `main` (run 47006313414) | GitHub emulator, API 34 | 9 of 11 jobs pass; BUG-028…030 (see "Device run") |

## New QA tests

| File | Cases | Result | Covers |
|---|---|---|---|
| `packages/zaghlol_parsing/test/qa/qa_llm_scrub_test.dart` | 11 | 8 fail, 3 pass | FR-LLM-03, FR-LLM-18 (BUG-023) |
| `packages/zaghlol_domain/test/qa/qa_suggest_essentials_test.dart` | 3 | 2 fail, 1 pass | ask-llm §3.3, Q-25 (BUG-024) |
| `packages/zaghlol_domain/test/qa/qa_ask_math_spec_test.dart` | 11 | all pass | §3.2 what-if examples, EC-23, §3.4a bands (D-93) |
| `app/test/qa/qa_not_mine_recurring_test.dart` | 4 | 3 fail, 1 pass | T-373 (BUG-026) |
| `app/test/qa/qa_ingest_cross_rate_test.dart` | 3 | 1 fails, 2 pass | D-97, T-376 (BUG-027) |

These tests failed on `f5635068` (the evidence) and pass after the QA batch of 3 Dec (`batch/2026-12-03-qa`), which fixed BUG-023…028.

## Checked and found correct (no bug)

- What-if, saving-suggestion and investment-band maths match the SRS worked examples (19,200 EGP; bands at 100 EGP and 0.25 g of 21K).
- The quota month uses the real `Africa/Cairo` zone (summer time handled).
- The reference masker handles Arabic prefixes («بكارفور», «وطلبات», «فالطلبات»), case, a trailing suffix ("carrefour-maadi") and bank names in Arabic and Latin script. A misspelled merchant ("Carefour") is sent as typed; the SRS accepts that limit.
- The LLM categorisation eligibility rule refuses transfers, cash, income, person-like names and any identifier-shaped text, and fails closed.
- The template filler refuses digits of any script, number-like symbols, format characters and a list of number words. Egyptian number words outside the list (for example «خمسمية», «ألفين») can still pass; that is the accepted residual already tracked as FU-409.
- Hide-amounts covers the online helper's answers (team tests, AC3).
- T-370: no lifetime Gold product is left in app or backend code.
- T-374: the one-time move to Bank fees touches only uncategorised fee rows.
- New screens since 26 Nov: no hard-coded user-facing strings found.

## Device run

`device-flows` on `main` (run 47006313414, started by QA; failed jobs re-run once).

| Job | Attempt 1 | Re-run | Verdict |
|---|---|---|---|
| T-348 online helper (fake backend, ar + en) | pass | – | pass |
| Automatic category (fake backend) | pass | – | pass |
| SMS month story | pass | – | pass |
| E2E-09…12 (export, language, lock, wipe) | pass | – | pass |
| Explorer base-a, base-b, new, variants-a/b/c | pass | – | pass |
| E2E-04/05/06 | E2E-04 fail | E2E-04 fail | **BUG-028** (E2E-05 and E2E-06 pass) |
| Device flows (Type/Say/Scan, SMS, cash, Rive) | 3 checks fail | Gradle build failed (CI) | **BUG-028**, **BUG-029**, **BUG-030** (seen once) |
| Killed app, ignored card, notification | E2E-03 fail | pass | flaky, not a bug |

E2E-03 (an SMS that arrives while the app is force-stopped is saved at the next launch) failed once with `saved=false` after 61 s and passed on the re-run. It's recorded as emulator flakiness. If it fails again, look at the launch catch-up.

## Risks and areas not tested

- **Bank fees on synced installs (risk, not verified):** an install whose catalogue was synced past the bundled seed only gets the `fees` category if an operator imports the new seed into the backend catalogue. Until then the one-time move of fee rows does not run on those phones. Check the production catalogue.
- Live backend LLM endpoints (attestation, quota, spend cap) were not called; only unit tests ran.
- iOS was not run (CI only).
- Converted income/transfer details (FU-467: the detail screen shows original and rate only for purchases) are a known follow-up, not re-reported.

## After the fixes (`batch/2026-12-03-qa`)

`device-flows` run 47019643127 on the batch branch: E2E-04 passes, and the device-flows Type step saves and shows the row on Home (BUG-028 fixed on the device). The two checks behind BUG-029 and BUG-030 fail again, so both are real and still open. The rest of the run matches `main`.
