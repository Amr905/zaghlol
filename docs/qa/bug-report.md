# Bug report

_IDs BUG-015…018 were first published locally as BUG-010…013; renumbered on 25 Nov because QA B57 (`bug-report-2.md` in the repo) used BUG-010…014 for other bugs._

Audit of `Amr905/zaghlol`, branch `main` @ `bc5b9d1d` (merge of PR #76), 19 Nov 2026.
Every bug below was reproduced or read directly in the code during this audit. Nothing was fixed; no application code was changed.

| ID | Severity | Title | Requirement / task |
|---|---|---|---|
| BUG-001 | HIGH | A release build trusts no backend key, so sync and Gold cannot work in release | FR-GOLD-02/04, FR-SYNC-04, T-140, FU-115 |
| BUG-002 | MEDIUM | Backend API process aborts (exit 134) on every graceful shutdown | T-005, FU-023, NFR-BE-02 |
| BUG-003 | MEDIUM | Two operator endpoints in the API contract do not exist | FR-BE-10, backend-api.md §5, T-137 |
| BUG-004 | LOW | `Zaghlol-App` header is "required" in the contract but not checked on install registration | backend-api.md §1, OpenAPI |
| BUG-005 | LOW | Three request limits in the contract are not enforced as `400` | OpenAPI `zaghlol-v1.yaml` |
| BUG-006 | LOW | SRS no longer matches two product decisions that are implemented | FR-CAT-01, FR-CHT-02 |
| BUG-007 | LOW | `flutter analyze` fails on a clean checkout of `main` | CLAUDE.md §7 (Definition of Done) |
| BUG-008 | LOW | Status documents contradict each other; README says "zero-backend" | CLAUDE.md §9, docs/workflow |
| BUG-009 | LOW | `installs.catalog_version` accepts negative values at database level | backend-schema.md |
| BUG-015 | MEDIUM (FIXED, QA batch 26 Nov) | Gold paywall never leaves "Loading prices…" when the store has no offers | FR-GOLD-01, explorer finding 16 |
| BUG-016 | MEDIUM (FIXED, QA batch 26 Nov) | App icon is Flutter's default logo on Android and iOS, not Captain Zaghlol | CLAUDE.md §8, docs/02-design/brand |
| BUG-017 | LOW (FIXED, QA batch 26 Nov) | About screen shows two identical unlabelled "Not updated yet" lines | FR-SYNC-06 |
| BUG-018 | LOW (FIXED, QA batch 26 Nov) | Card-filter sheet opens under the tab bar; the Add button covers its "Done" button | FR-HOME-05, FR-CARD-01 |
| BUG-019 | LOW (FIXED, QA batch 26 Nov) | Transfer pairing returns "ambiguous" when the pool contains the leg itself, against its documented contract | BR-XFR-01 |
| BUG-020 | LOW | Decision IDs D-67…D-70 each name two different decisions in the SRS | requirements.md §2 |
| BUG-021 | LOW (FIXED, QA batch 26 Nov) | Top-merchants explanation shows the visit count as a bare "(6)" | FR-CHT-03 |
| BUG-022 | LOW | Top-merchants tip always says "one visit a week", whatever the merchant or the number of visits | FR-CHT-03 |
| BUG-023 | HIGH (FIXED, QA batch 3 Dec) | Online helper sends a full card or phone number typed with dots, slashes, commas or underscores | FR-LLM-03, FR-LLM-18, D-92, T-328 |
| BUG-024 | MEDIUM (FIXED, QA batch 3 Dec) | Saving suggestions can tell the user to cut rent (and transport): the essential list uses category codes the catalogue does not have | ask-llm §3.3, Q-25, T-326/T-342 |
| BUG-025 | MEDIUM (FIXED, QA batch 3 Dec) | `backend-ci` is red on `main` since batch 100: a seed test still expects 16 categories | T-374, CLAUDE.md §6 (batch merge) |
| BUG-026 | MEDIUM (FIXED, QA batch 3 Dec) | "Not mine" accounts still count in subscriptions, instalments, bills due, Home upcoming dues and net worth | T-373, D-100 (2) |
| BUG-027 | MEDIUM (FIXED, QA batch 3 Dec) | A EUR, SAR, GBP or KWD purchase on an EGP card never gets a daily-rate estimate, though the app holds the rates | D-97, T-309, T-376 |
| BUG-028 | HIGH (FIXED, QA batch 3 Dec; confirmed on the emulator) | Saving a new expense with a category leaves the editor open; the row is saved but Home never shows it (emulator, twice) | FR-TXN-01 (manual add), T-295, E2E-04 |
| BUG-029 | LOW (design question for the PO) | On a 320 × 640 dp screen the floating Add button covers Home content at rest (emulator, twice) | T-237 device check, FAB-mockup |
| BUG-030 | LOW (FIXED, 3 Dec: device-test timing, not the app) | Review screen: "Show original" no longer reveals the SMS text (emulator, twice) | FR-REV (original SMS on review cards, batch 30) |

BUG-015…018 were found on the emulator in a second session (19 Nov, evening). BUG-023…030 were found in QA round 3 (3 Dec, `main` @ `f5635068`) by independent tests in `*/test/qa/` and the `device-flows` emulator run 47006313414. No CRITICAL bug was found. That statement covers only what was tested: see `release-readiness.md` for what was not.

---

## BUG-001 — A release build trusts no backend key

- **Severity:** HIGH (blocks the paid tier and catalog sync in any store build). Known to the team and intentional as a fail-closed default; it is listed here because it must be closed before release.
- **Related:** FR-GOLD-02, FR-GOLD-04, FR-SYNC-04, FR-ZAK-06; T-140 (BLOCKED), FU-115.
- **How verified:** code inspection. A release build was not produced or run in this audit.
- **Steps to reproduce:**
  1. Open `app/lib/features/catalog_sync/application/sync_providers.dart` line 38: `releaseResponseKeys` is an empty list.
  2. Open `app/lib/features/gold/application/entitlement.dart` line 46: `releaseEntitlementKeys` is an empty list.
  3. `devBackendKeys` is forced empty when `kReleaseMode` is true (same file, line 54).
- **Expected:** a release build pins the production sync and entitlement public keys.
- **Actual:** with no key, no `Zaghlol-Signature` and no entitlement token can verify. The app drops every sync body and never grants Gold. Feature flags can never be switched on remotely.
- **Evidence:** the source comment at `entitlement.dart:43-45`: "Empty until T-140 creates the production keys (FU-115): with no key nothing verifies".
- **Suspected root cause:** production KMS keys do not exist yet because hosting is undecided (BLK-04).
- **Recommended fix:** after T-140 creates the keys, embed the public JWKs, and add a CI check that fails a `prod` flavor build while either list is empty.

## BUG-002 — Backend API aborts on graceful shutdown

- **Severity:** MEDIUM. No data loss was observed, but every deploy, scale-down or restart ends in a crash with a stack trace, and the exit code is always 134 instead of the value the code intends to return.
- **Related:** T-005, FU-023 (non-zero exit when a start-up guard stops the host).
- **Steps to reproduce:**
  1. Build the backend (`dotnet build Zaghlol.sln -c Release`).
  2. Start PostgreSQL 17, apply `deploy/db/bootstrap-roles.sql`, run the migrator, create dev keys (`tools/dev-keys.sh`).
  3. Start `Zaghlol.Api.dll` in `Development`; wait for `GET /v1/health` = 200.
  4. Send `SIGTERM` to the process (what Docker, Cloud Run and Kubernetes send).
- **Expected:** clean stop, exit code 0.
- **Actual:** `Unhandled exception. System.ObjectDisposedException: Cannot access a disposed object. Object name: 'IServiceProvider'.` at `Program.cs:line 133`; exit code 134. The exception was in the API log of every run I checked (3); the exit code was measured once.
- **Evidence:** `docs/qa/evidence/api-shutdown.log`; script `docs/qa/tools/run_backend_local.sh` prints `API exit code after SIGTERM: 134`.
- **Root cause:** `Program.cs` reads `app.Services.GetRequiredService<HostExitCode>()` after `await app.RunAsync()`; `RunAsync` disposes the host, so the provider is gone.
- **Recommended fix:** resolve `HostExitCode` before `RunAsync` (it is a singleton) and return its value afterwards. Add a test that starts the host, stops it and asserts exit code 0.

## BUG-003 — Two operator endpoints in the contract do not exist

- **Severity:** MEDIUM. Operators cannot see "request my bank" submissions or daily-active counts through the API; the data is collected but has no reader.
- **Related:** FR-BE-10 ("operators see a ranked list"), backend-api.md §5 role table, OpenAPI operations `adminListBankRequests` and `adminDailyActive`.
- **Steps to reproduce:** against a running backend, `GET /admin/v1/bank-requests` and `GET /admin/v1/metrics/daily-active` with no token.
- **Expected:** `401` (as the other 9 admin routes tested return), and `200` for an operator.
- **Actual:** `404 NOT_FOUND` for both. No `MapGet` for either path exists under `backend/src/Zaghlol.Api`.
- **Evidence:** `api_blackbox_results.json` cases API-127 and API-128; route list from `grep -rn "Map(Get|Post|Put|Delete)" backend/src/Zaghlol.Api`.
- **Suspected root cause:** the read side was left for T-137 (ops CLI, TODO) and no task owns the two routes. The contract tests do not fail on a declared operation that has no route.
- **Recommended fix:** implement both routes with the documented roles, or remove them from the OpenAPI file and backend-api.md until they exist. Make the contract test fail when a declared operation has no route.

## BUG-004 — `Zaghlol-App` header not checked on install registration

- **Severity:** LOW.
- **Steps to reproduce:** `POST /v1/installs` with a valid body and `Idempotency-Key` but (a) no `Zaghlol-App` header, (b) `Zaghlol-App: android 1.0`.
- **Expected:** `400 VALIDATION_FAILED` (the OpenAPI parameter is `required: true` with a pattern; `/v1/sync` does return 400 in both cases, F-02 and F-03).
- **Actual:** `201` in both cases (API-014, API-015).
- **Root cause:** only `SyncEndpoints.TryReadAppVersion` reads the header.
- **Recommended fix:** validate the header in one shared filter for every `/v1` app operation, or mark it optional in the contract where it is unused.

## BUG-005 — Contract limits not enforced as `400`

- **Severity:** LOW. No invalid data was stored in any case.
- **Cases:**
  1. `purchaseToken` of 513 characters (contract `maxLength: 512`): `422 PURCHASE_TOKEN_INVALID` instead of `400 VALIDATION_FAILED` (API-083, F-23).
  2. `bankRequests[].country = "eg"` (contract pattern `^[A-Z]{2}$`): `200`, the row is silently dropped (API-048, F-04).
  3. `bankRequests[].channel = "email"` (contract enum `sms | notification`): `200`, silently dropped (API-049, F-04).
- **Side effect of 2 and 3:** the call counts as the install's one effective sync for 24 hours.
- **Recommended fix:** decide which behaviour is intended and make the OpenAPI file and the server agree. If silent drop is intended for bank requests, say so in the schema description as it does for contributions.

## BUG-006 — SRS out of date for two implemented decisions

- **Severity:** LOW (documentation), but it makes two requirements fail as written.
- **FR-CAT-01:** "Ship the 14 system categories". The seed (`tools/catalog_build/data/catalog_seed.csv`) has 16 category rows (PO decisions CAT-INSTAPAY and CAT-CASH).
- **FR-CHT-02:** "Free users get 4 core charts… Others show a Gold-locked preview". All 12 charts are free (`GoldGate.chartsOpenToFree`, PO decision CHARTS-FREE, 16 Nov).
- **Recommended fix:** update the SRS (and the entitlement matrix in §5.2) or revert the behaviour. The decisions are recorded only in `docs/workflow/PO_DECISIONS.md`.

## BUG-007 — `flutter analyze` fails on a clean checkout

- **Severity:** LOW.
- **Steps to reproduce:** clean clone of `main`, Flutter 3.47.9, `flutter pub get`, `flutter analyze` at the repo root.
- **Expected:** "No issues found" (Definition of Done §7).
- **Actual:** exit code 1: `warning • Flutter applications using Riverpod must contain a ProviderScope at the root of their widget tree • app/lib/main.dart:67:3 • missing_provider_scope`.
- **Evidence:** `docs/qa/evidence/analyze.log`.
- **Note:** GitHub Actions run 44394261225 (`app-ci`, same tree) is green, so the result depends on the environment. The `// ignore: missing_provider_scope (…)` comment on line 66 carries a trailing explanation in brackets; whether that is why the ignore is not honoured here was not established.
- **Recommended fix:** move the explanation to its own comment line so the ignore is a bare rule name, and confirm the plugin actually runs in CI.

## BUG-008 — Status documents contradict each other

- **Severity:** LOW.
- `docs/implementation-status.md` lists T-059, T-099 and T-159 as `TODO`; `docs/workflow/LEAD_HANDOFF.md` says all three were built in batch 39.
- `docs/workflow/PHASE_LOG.md` stops at 8 Nov.
- `README.md` line 3 says "zero-backend", against CLAUDE.md §9 ("Never claim 'no server'").
- The local folder `C:\Projects\Zaghlol` is a documents-only snapshot from 3 Nov with empty `app/` and `backend/`; it is not a git checkout.
- **Recommended fix:** correct the three task rows, the README line and the phase log; replace the local folder with a real clone.

## BUG-009 — `installs.catalog_version` has no lower bound in the database

- **Severity:** LOW. The API rejects a negative `catalogVersion` (API-041).
- **Steps to reproduce:** as a database superuser, insert an `installs` row with `catalog_version = -1`.
- **Expected:** CHECK violation, like `platform` (D-01).
- **Actual:** accepted (D-03).
- **Recommended fix:** add `CHECK (catalog_version >= 0)` in a migration.

## BUG-015 — Gold paywall stuck on "Loading prices…"

- **Severity:** MEDIUM. The user can close the screen, but cannot buy, retry or learn what is wrong.
- **Environment:** emulator, Pixel 10 Pro XL AVD, Android 17 (API 37), `zaghlol-devSms-debug-apk` from app-ci run 44394261225 (same tree as `main`). Google Play cannot sell products for this package.
- **Steps to reproduce:** Settings → Zaghlol Gold banner; wait.
- **Expected:** after 8 seconds (`goldStoreTimeout`), "prices failed" with a retry button, as the paywall code and `store_timeout_test.dart` describe.
- **Actual:** three empty plan placeholders and "Loading prices…" for more than 30 seconds; reproduced after closing and reopening (20 s more). "Restore purchases" on the same screen did fail cleanly ("The store reported a problem. Try again in a bit."), so the store connection itself answers.
- **Evidence:** screenshots taken during the session (described in `test-results.md` §5).
- **Root cause (found 26 Nov):** Riverpod 3 retries a failing provider automatically. `goldOffersProvider` failed after 8 s, showed the error for a fraction of a second, then went back to loading, again and again. The host test passed because it built its container with `retry: null`. Fixed in the QA batch of 26 Nov by turning the retry off for this provider; not yet re-checked on a device.
- **Earlier note:** not established; no device logs were available. The 8-second timeout wraps only `queryProductDetails`; something that runs before it, or the provider being rebuilt without settling, may keep it in loading. The host test fakes the store, so it cannot catch this.
- **Recommended fix:** reproduce with `adb logcat` on an emulator without Play billing; add a device or integration test for the "store unavailable" path.

## BUG-016 — App icon is the Flutter default

- **Severity:** MEDIUM. It would ship to the stores as is.
- **Steps:** install any flavour; look at the launcher or the system app list.
- **Expected:** Captain Zaghlol icon (approved in Phase 2; files `docs/02-design/brand/zaghlol-app-icon-*.png`).
- **Actual:** Flutter logo. `app/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` has the same MD5 (`afe1b655…`) as Flutter's template icon; iOS `Icon-App-1024x1024@1x.png` has the same MD5 (`c785f893…`) as Flutter's template.
- **Recommended fix:** generate launcher icons from the brand files (adaptive icon on Android), and add a CI check that the icons differ from Flutter's template.

## BUG-017 — About screen: two identical unlabelled lines

- **Severity:** LOW.
- **Steps:** fresh install, never synced; Settings → About.
- **Expected:** "Merchant list updated …" and "Prices updated …", or a labelled "not updated yet" for each (FR-SYNC-06).
- **Actual:** "Not updated yet (works offline)" twice, with nothing saying which is which.
- **Root cause:** `about_screen.dart` lines 52 and 57 both fall back to `aboutMainNeverSynced`.
- **Recommended fix:** a fallback string per row, e.g. "Merchant list: not updated yet".

## BUG-018 — Card-filter sheet covered by the tab bar and Add button

- **Severity:** LOW (a workaround exists).
- **Steps:** Home → filter icon.
- **Expected:** a bottom sheet above the tab bar and the floating Add button.
- **Actual:** the sheet opens under the tab bar; the Add button covers all but the first letter of "Done". Tapping that letter does close the sheet. With many cards, the end of the list would also sit under the tab bar.
- **Recommended fix:** show the sheet on the root navigator (`useRootNavigator: true`), or hide the Add button while a sheet is open; add a golden test with the sheet open.

## BUG-019 — Transfer pairing breaks its own contract when the pool contains the leg

- **Severity:** LOW (latent). Found 26 Nov on `main` @ `89583b27` by an independent QA test (`packages/zaghlol_parsing/test/qa/qa_independent_spec_test.dart`, TC-XFR-003b).
- **Steps:** call `decideSameCurrency(a, [a, b])` with `a` = 1,000 EGP out of NBE and `b` = 1,000 EGP into CIB two minutes later.
- **Expected:** `PairWith(b)`. The function's comment says the pool "may contain [leg]; it is ignored".
- **Actual:** `AmbiguousMatch`. With `[b]` alone it pairs.
- **Root cause:** `transfer_matching.dart` runs the reverse check on `[...all, leg]`, so the leg is counted twice when it is already in the pool, and "exactly one reverse candidate" fails.
- **Impact today:** none seen. The app's only caller (`transfer_pairing.dart`) leaves the leg out of the pool. A future caller that trusts the comment would stop pairing every self-transfer and send them all to "ask the user".
- **Recommended fix:** drop the leg from `all` before both checks (or fix the comment), and add the two-element case to the existing "leg ignores itself" test, which only checks a pool of one.

## BUG-020 — Duplicate decision IDs in the SRS

- **Severity:** LOW (documentation).
- **Where:** `docs/01-requirements/requirements.md` §2 on `main` @ `89583b27`.
- **Actual:** D-67 is both "XAD hidden" and "Hide amounts in the app"; D-68 is both "Late-month salary" and "Chart periods"; D-69 is both "Hidden accounts still count" and "App size budget"; D-70 is both "Dark-mode quip" and "Lost database key".
- **Impact:** code comments, tests and task files that cite one of these IDs cannot be traced to one decision. The test catalogue cannot attribute tests that cite them.
- **Recommended fix:** renumber the later four and update the references.

## BUG-021 — Top-merchants explanation: unlabelled visit count

- **Severity:** LOW (readability). Found 26 Nov by `app/test/qa/chart_explanations_reflect_data_test.dart`.
- **Actual:** "Carrefour is first with EGP 3,200.00 (6), then Talabat with EGP 2,100.00." Nothing says the 6 is the number of visits. Same in Arabic.
- **Fix (QA batch, 26 Nov):** "(visits: 6)" / "(عدد المرات: 6)", a form that needs no plural rules. Copy deck updated. The wording is QA's; the PO or the copy reviewer may prefer another.

## BUG-022 — Top-merchants tip ignores the data

- **Severity:** LOW. Open.
- **Actual:** the tip "Group your {merchant} shopping into one visit a week" is shown for the top merchant whenever it is not on the protected list. It does not look at the number of visits or the length of the period, so a merchant visited twice in a month, a ride app or a subscription gets the same advice.
- **Expected (FR-CHT-03):** a tip computed from the user's data.
- **Recommended fix:** show it only when visits per week in the period are above one (and for shop-type categories), otherwise fall back to an amount-based tip or none. Needs a product decision, so it is not changed here.


## BUG-023 — Online helper sends full card and phone numbers typed with other separators

- **Severity:** HIGH (privacy; the feature is behind the `ask_llm` flag, off by default). Found 3 Dec on `main` @ `f5635068`.
- **Requirement:** FR-LLM-03 says the phone replaces "full card/account numbers (any run of ≥ 8 digits)" and phone numbers before anything is sent. CLAUDE.md §2.1 and D-92 make this a privacy rule.
- **Steps:** run the app's own pipeline (`ClientScrub.apply` then `ReferenceMasker.mask`, as `llm_ask_flow.dart` does) on these questions:
  - "how much did I spend with 4111.1111.1111.1111"
  - "how much on card 5555.6666.7777.4321 last month" (4321 is the user's own card)
  - "spent on 4111/1111/1111/1111?", "…4111,1111,1111,1111?", "…4111_1111_1111_1111"
  - «كام صرفت بـ ٤١١١.١١١١.١١١١.١١١١ الشهر اللي فات»
  - "what did I send to 01 00 12 34 567", "…0 1 0 0 1 2 3 4 5 6 7"
- **Expected:** the 16-digit number and the phone number are replaced (`⟦NUMBER⟧`, `⟦PHONE⟧`), and the user's own card becomes `⟦CARD_1⟧`.
- **Actual:** every one of these questions is sent unchanged. The space- and dash-separated forms are caught (controls pass).
- **Evidence:** `packages/zaghlol_parsing/test/qa/qa_llm_scrub_test.dart`, 8 failing cases and 3 passing controls.
- **Root cause:** `client_scrub.dart` joins digit groups only across one space or dash (`_digitRun`), and `_sepPhone` allows a separator only after the prefix and between single digits. The backend's `QuestionScrubber.cs` uses the same patterns, so the defence-in-depth layer misses the same cases. The masker's last-4 rule doesn't fire because the last 4 digits are glued to the rest by a dot.
- **Recommended fix:** treat any run of digits joined by single separators from `[ .,/_\-]` (and their Arabic and fullwidth forms) as one number before the ≥ 8 check. Keep comma-grouped amounts (groups of exactly 3 after the first) as amounts. Make the same change in `QuestionScrubber.cs` and add the cases to the shared vectors.
- **Fix (QA batch, 3 Dec):** `client_scrub.dart` and `QuestionScrubber.cs` join digit groups across one space, dot, comma, slash, underscore or dash (Arabic and fullwidth forms folded first) and keep a run only when it is an amount (`1,250,000.50`, `1250000.50`) or a date (`15/12/2025`, `2025-12-15`). Tests: the QA file now passes (17 cases), plus 9 new backend cases.

## BUG-024 — Saving suggestions can suggest cutting rent

- **Severity:** MEDIUM (wrong advice; behind `ask_llm`).
- **Requirement:** ask-llm §3.3 says essential categories (Q-25: rent, bills, groceries, health, education, fees, debt, work transport) are never suggested for cuts.
- **Steps:** `suggestSavings` with a rising `sys:housing` category (4,000 → 6,000 → 11,000 EGP), as `PlanExecutor._suggest` calls it.
- **Expected:** no suggestion for rent.
- **Actual:** "Housing, Rent & Home" is suggested (S1/S3).
- **Evidence:** `packages/zaghlol_domain/test/qa/qa_suggest_essentials_test.dart` (2 failing, 1 control passing).
- **Root cause:** `defaultEssentialCategoryIds` (mascot_rules.dart) holds `rent`, `utilities`, `installments`, `work_transport` and `transport_work`, none of which is a catalogue code. Rent is `housing` in the seeded catalogue. Chart explanations were already switched to the catalogue's needs/obligations buckets (`essentialCategoryIdsProvider`), but `PlanExecutor._suggest` still passes no set, so the hard-coded default applies.
- **Recommended fix:** pass `essentialCategoryIdsProvider`'s set into `suggestSavings` from the plan executor, and fix the default list (`housing` for rent) for any other caller.
- **Fix (QA batch, 3 Dec):** `planExecutorProvider` passes the catalogue's needs/obligations categories (`essentialCategoryIdsProvider`) to PL-SUGGEST, and the default list now holds `housing`.

## BUG-025 — `backend-ci` fails on `main` since batch 100

- **Severity:** MEDIUM (process: `main` is red; the next backend batch will fail CI for a reason it didn't cause).
- **Evidence:** run 46779049195 (`batch/2026-12-02-100`, head `da799cf7`, now on `main`): job "build, format, test" fails `BundledSeedCsvTests.TheFileParsesIntoSixteenCategoriesAndTheMerchantList` ("Expected: 16, Actual: 17"). Reproduced locally on `f5635068` (1,557 passed, 1 failed).
- **Root cause:** T-374 added the `fees` category to `tools/catalog_build/data/catalog_seed.csv`, which the backend copies. The test still expects 16. The batch's later commits did not touch `backend/`, so `backend-ci` did not run again, and PR #156 merged with the last backend run red.
- **Recommended fix:** update the test to 17 (and say why). Process: before merging a batch, check the latest run of every workflow the batch triggered, not only the runs on the PR's head commit.
- **Fix (QA batch, 3 Dec):** the test expects 17 categories and checks that `fees` is one of them.

## BUG-026 — "Not mine" accounts still count in recurring-item totals and net worth

- **Severity:** MEDIUM.
- **Requirement:** T-373 / D-100 (2): a hidden ("not mine") account is excluded from "every total, budget, chart, insight … and Ask answer"; its balance is already left out of net worth.
- **Steps:** two accounts, each with an active monthly subscription and an instalment; mark one "not mine".
- **Expected:** the subscriptions chart, the instalment timeline (which feeds the online helper's PL-BILLS-DUE answer and the Home "upcoming dues") and net worth leave out the hidden account's items.
- **Actual:** they still count. In net worth, a hidden BNPL account's balance is dropped but its instalments are still added as liabilities.
- **Evidence:** `app/test/qa/qa_not_mine_recurring_test.dart` (3 failing, 1 control passing).
- **Root cause:** `ChartRepository._recurring` and `NetWorthRepository.breakdown` select `recurring_items` with no `accountCountsSql` / `is_hidden` check. The T-373 design note covers transaction queries only.
- **Recommended fix:** leave out items whose `account_id` is hidden in `_recurring` and in the net-worth instalment loop. Same for PL-SUGGEST's subscription input.
- **Fix (QA batch, 3 Dec):** `ChartRepository._recurring` and the net-worth instalment loop leave out items on hidden accounts. One filter covers the subscriptions chart, instalment timeline, upcoming dues, PL-BILLS-DUE and PL-SUGGEST's S2.

## BUG-027 — Non-USD foreign purchases on an EGP card never get a daily-rate estimate

- **Severity:** MEDIUM.
- **Requirement:** D-97 / T-309 (and T-376 for income and transfers): with no billed amount in the message, the original × today's daily rate is stored as an estimate (≈).
- **Steps:** store the rates a USD-based feed delivers (1 USD = 50 EGP, 1 USD = 0.92 EUR) and ask the ingest store for a EUR → EGP daily rate.
- **Expected:** ≈ 54.3478 EGP per EUR, the same path the app's own ≈ view uses (`FxTable.convertApprox` goes through the common USD base).
- **Actual:** `null`, so ingest keeps the EUR amount on the EGP card and opens a "we don't know the rate" review item for every such message.
- **Evidence:** `app/test/qa/qa_ingest_cross_rate_test.dart` (USD control and ≈-view control pass; EUR → EGP fails).
- **Root cause:** `DriftIngestStore.dailyRateE9` looks only for a direct or inverse pair. The backend feed is quoted in USD (`PriceSymbols.FxBase`), with `SAR,EUR,GBP,KWD` as the default extra currencies (`PriceProviderFactory`), so only USD can ever convert.
- **Recommended fix:** derive the cross rate through the feed's base (one rounding, as `FxTable` does). Use the older of the two `as_of` dates for the 72-hour check.
- **Fix (QA batch, 3 Dec):** `DriftIngestStore.dailyRateE9` falls back to a cross rate through a common base that has both rows, each within the freshness limit, rounded once (half up).

## BUG-028 — The add-expense editor stays open after Save

- **Severity:** HIGH (the main manual-entry flow; the user sees nothing happen after Save, and a second save or a back press is likely). Found 3 Dec on the GitHub emulator (API 34, `devSms` debug), `main` @ `f5635068`.
- **Steps (both device tests do this):** fresh install → Add → Type → amount 125.50 → category "Groceries & Supermarkets" → Save.
- **Expected:** the editor closes, the "Saved!" toast shows and the row is on Home (E2E-04).
- **Actual:**
  - `device_flows_test.dart:158`: 1.5 s after Save, the "Add expense" editor title is still on screen (run 47006313414, attempt 1).
  - `e2e04_manual_device_test.dart:94`: the row is in the database (amount 12550, `sys:groceries`, source `manual`, all checked), but it does not appear on Home within 30 s. Same result on the re-run (attempt 2), so this is not flakiness.
  - Both jobs passed on 26 Nov (run 45850640938, `59e6c5ad`).
- **Likely root cause (hypothesis, not proven):** since T-295 the editor calls `navigator.pop` only after `await savedToastBudgetLine(...)`. That function awaits `budgetScreenDataProvider.future`. If that provider (or one it watches, such as `paydayScheduleProvider`) throws on a fresh install, Riverpod 3's default automatic retry keeps it loading for minutes, the future does not complete, and the editor never pops. That's the same pattern as BUG-015. Unit and widget tests run with `retry` switched off, which would explain why they pass.
- **Recommended fix:** pop first, then compute the budget line and show the toast (or bound the wait with a short timeout). Then check the providers on this path for errors on a fresh install, and decide retry per provider (the BUG-015 sweep).
- **Fix (QA batch, 3 Dec):** the editor closes as soon as the row is saved; the budget line is looked up afterwards, with an 800 ms limit (`savedToastBudgetWait`), and the toast shows without it when it is late. Widget test `BUG-028: Save closes the editor at once …` fails with the old order. The device cause is not proven; the branch's `device-flows` run is the check.
- **Device check (3 Dec):** `device-flows` run 47019643127 on `batch/2026-12-03-qa`: E2E-04 passes and the device-flows Type step reaches `04-home-with-row` (both failed on `main`).

## BUG-029 — Add button covers Home content on a small screen

- **Severity:** LOW. Seen once (run 47006313414, attempt 1). The re-run failed earlier in the Gradle build, so it gave no result.
- **Evidence:** `sms_device_cash_test.dart`: `CASH_DEVICE HOME content under Add: 1` on a 320 × 640 dp screen (Add at `LTRB(129, 547, 191, 609)`). The check passed on 26 Nov.
- **Likely cause:** Home has grown since 26 Nov (the automatic-category discovery card, T-362, and the payday title, T-305), and the bottom padding that keeps the last item clear of the floating Add button no longer covers it at rest.
- **Next step:** open the job's screenshot `cash-02-zaghlol-add-vs-send` (artifact `device-flows-android-api34-scenario`), which the QA workspace could not download.
- **Re-check (3 Dec):** failed again in `device-flows` run 47019643127 on `batch/2026-12-03-qa` (the QA fixes don't touch this area), so it is not flakiness. Still open. Possibly the same cause for BUG-029 and BUG-030: content scrolled to the bottom edge sits under the floating Add button and bottom bar, so a tap there lands on the button (the review card's widget itself has not changed since 26 Nov). The screenshots `cash-02-…` and `sms-03-review` (artifacts `…-scenario`, `…-flows`) will settle it.
- **Classification (3 Dec):** design C-02 raises the Add 34 dp into the body on purpose and asks only that lists end with 40 dp so their last row can scroll clear. It does not promise that nothing sits under the Add while a long Home is at the top. Home meets C-02 (it ends with `fabClearance`). The device check (`sms_device_cash_test.dart`, "Add covers no Home content at rest") is stricter than the design, and it fails now that Home has more content (T-362's discovery card, T-305's payday title). **PO decision needed:** either keep C-02 and relax the check to "the end of Home scrolls clear of Add", or change the design (for example, enough empty space under Home's last item at the top position, or a lower Add). No code changed.
- **Screenshot (3 Dec, `device-shots` branch, `1c84efe6…/flows/cash-03-home-add.png`):** at rest on 320 × 640, the Add circle covers part of the bottom tip card ("Got a paper receipt? Snap it from the Add button and I'll …"); scrolling reveals it. In the full `device-flows` run this check is reported but does not fail the job (`device-flows.sh` ignores `cash_rc` outside `SMS_ONLY`).

## BUG-030 — "Show original" on a review card does not show the SMS

- **Severity:** LOW. Seen once (same run; the re-run gave no result, as above).
- **Evidence:** `sms_device_test.dart`: `REVIEW_SCREEN cardsWithOriginal=1 open=3`, then `PROBLEM Show original reveals the SMS text`. The check passed on 26 Nov.
- **Next step:** look at screenshot `sms-03-review` and the review card changes since 26 Nov (T-357 counterparty kind, T-361 AI chip and Right/Wrong controls on rows).

---
- **Re-check (3 Dec):** failed again in `device-flows` run 47019643127 on `batch/2026-12-03-qa` (the QA fixes don't touch this area), so it is not flakiness. Still open. Possibly the same cause for BUG-029 and BUG-030: content scrolled to the bottom edge sits under the floating Add button and bottom bar, so a tap there lands on the button (the review card's widget itself has not changed since 26 Nov). The screenshots `cash-02-…` and `sms-03-review` (artifacts `…-scenario`, `…-flows`) will settle it.
- **C-02 gap found while diagnosing (fixed, 3 Dec):** the review list ended with 16 dp and the transactions list with 24 dp. Design C-02 asks for 40 dp (`ZSpacing.fabClearance`) so the last row can scroll clear of the raised Add, and both now have it. Test: `review_add_clearance_test.dart`.
- **Cause and fix (3 Dec):** the device test's own diagnostics (`device-flows` run 47080330019) showed the row at y 544–602 before `ensureVisible` and at 240–298 after it. On the device, the old test tapped right after `ensureVisible`, before the scroll had reached the screen, so it tapped the row's old centre (160, 573), under the raised Add. The row only lands there since T-296 put a header on top of the review list. The test now waits 400 ms after `ensureVisible`, and the check passes on the emulator. The app's "Show original" works.

## Not bugs: expectations I withdrew

| Case | What happened | Why it is not a bug |
|---|---|---|
| API-063…065 | First "valid" sync returned only the throttle fields | My own earlier case (API-048) had used the install's 24 h window. Retested with fresh installs (F-01, F-11). |
| API-100 | Forged ID token answered `422 ID_TOKEN_INVALID`, I expected 400/401 | 422 is the documented code. |
| API-104, 106, 107 | `429 RATE_LIMITED` | The per-install limiter fired after my burst. Retested on fresh installs (F-26, F-28). |
| F-29 | Forged `Zaghlol-Account` header on `GET /v1/entitlement` answered 200 | backend-api.md §4.4: an account token that does not validate counts as absent; the token returned had `acct: null` and no Gold. |
| F-12 | A flag key I inserted (`qa_flag_on`) was not delivered | The server delivers only the keys it knows (`zakah`, `smart_roi`, `roi_named_products`). Toggling `zakah` was delivered correctly. |
| F-07 | A valid merchant contribution was not stored | Category codes are checked against the published catalog, and the test database had none. Recorded as BLOCKED, not failed. |
| D-04 | Hard `DELETE` of an install as superuser succeeded | The trigger vacates seats; it is not meant to block deletion. |
| Device | Money tab total looked like "ج.م" with no number | The dot before it is the Arabic-Indic zero "٠"; the card reads 0 EGP. |
