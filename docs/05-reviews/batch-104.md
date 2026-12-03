# Batch 104 review (code + security)

Branch `batch/2026-12-03-104` vs `origin/main`. Reviewer: Opus. Tests run: `flutter test -x golden test/features/accounts test/core/settings test/features/ingestion test/core/ui` — 843 passed. Goldens not run (app-regen).

## T-378 — account review remember bug + segmented buttons (C3)

**Verdict: APPROVED** (no blocker, no major)

### What was checked
- **Root cause**: ULID ids from ingestion never matched the old pattern; v2 has no id rule. Diagnosis holds for any Dart string.
- **Codec** (`settings_keys.dart`): base64url of UTF-8 per id, `~` + UTF-16BE form for lone surrogates, `v2|` prefix. Entries never contain `,`, `=` or `|`. Round trip is lossless; empty ids rejected. `v2|` cannot begin an old value (old ids start with a hex digit or `inst:`, or a ULID's leading digit 0-7; old map ids were escaped and have no `|`). Old `account_review_done` and `account_currency_assumed` values still read through the legacy paths; the next write is v2. Sorting makes equal sets store equal text.
- **Size cap**: 15000 chars (limit 16 KiB), checked on read for v2; an oversized stored v2 value reads as null (default). Legacy cap of 300 ids kept. About 300 UUID ids fit.
- **Ingestion (T-372)**: `_assume` skips on count cap and now on `fits` (encode + decode round trip), so a too-large map never fails the write inside the transaction (`drift_ingest_store.dart:346` uses `format`, which can no longer throw for size). Only ingestion touches this key (grep).
- **Fallback**: wraps only the `_writeDone` call in `_markDone`; catches `SettingsException`/`DbWriteException`; the account's own changes run before it and still surface their own errors. Without a session callback it rethrows. `pendingAccountReviewProvider` merges the session set. Does not hide real save failures.
- **Theme/UI**: `ZChipStyle.segment` uses `primary/onPrimary` and `primaryContainer/onPrimaryContainer` tokens, so True Black follows D-79; other chips unchanged (default `pill`); min 48dp, radius `ZRadius.md`; `_Segments` uses `Row`/`EdgeInsetsDirectional` (RTL-safe), labels up to 2 lines.
- **Strings**: `accountReviewRememberFailed` removed from both arb files and generated code; no remaining references. No hard-coded strings added.
- **Logging/privacy**: nothing logged; ids stay local. The stored ids are not encrypted differently from before (settings are in the encrypted DB).

### Findings

| # | Sev | Where | Issue | Change |
|---|-----|-------|-------|--------|
| 1 | minor | `account_review_providers.dart` `_markDone` / `settings_keys.dart` `AccountReviewDoneCodec.decode` | When the done set exceeds the 15000-char cap (several hundred live accounts), every later remember silently falls back to session-only; after a restart those accounts are pending again. Unlikely in practice, and the user is not trapped. | FU-475: drop oldest ids or prune reviewed ids to fit instead of failing. |
| 2 | nit | `account_review_screen.dart:~845` | `_Choice` is still used only by the link list; comment still says "single-choice chip". Fine, but a second chip style now exists in the screen. | FU-476: fold the link list into one chip style when the design asks for it. |
| 3 | nit | `settings_keys.dart` `AccountCurrencyAssumedCodec.decode` | Legacy branch keeps the 64-char id limit; a v2 entry has none. Intentional, harmless. | None. |

### Follow-ups
- **FU-475** (minor, T-378 lane): size-cap overflow of `account_review_done` falls back to session-only silently; prune to fit.
- **FU-476** (nit): `_Choice` vs `ZChipStyle.segment` duplication on the review screen.
