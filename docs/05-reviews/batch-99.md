# Batch 99 review (T-312)

Reviewer: code-reviewer (Opus). Diff: `origin/main...origin/batch/2026-12-02-99`.
Checks: `flutter analyze` clean; `flutter test -x golden test/features/accounts test/core/settings` = 288 passed, 0 failed. Goldens not run (CI regenerated them).

## T-312 — APPROVED

No blocker or major findings.

Checked:
- **Codec.** `inst:` ids are created in one place, `drift_accounts_repository.dart:67`, from `_institution()`: trimmed, 1..32 runes (`maxInstitutionRunes = 32`). The new `inst:.{1,32}` with `unicode: true` accepts every such id (`CIB-EG`, `bank.misr`, one letter, Arabic, 32 runes). It still rejects `inst:` with nothing after it, 33+ runes, and anything that is not a UUID or `inst:`. Old stored values (no `%`) decode unchanged. Escaping is `%`->`%25` first, then `,`->`%2C`; unescape does `%2C` first, then `%25`. `a%2C` becomes `a%252C` and reads back as `a%2C`, so it round-trips. Sorting happens after escaping, which is stable.
- **Save order.** If renaming succeeds and `_markDone` fails, the account stays pending and the user sees `accountReviewRememberFailed` («اتحفظ، بس…دوس الزرار تاني»). Retry re-runs the same writes with the same values (currency, label and kind updates, and `linkCard`, which returns early when already linked). It ends in the mark, so there is no loop. The stream re-emits, but `_Step` is keyed by id and keeps its text. Not-mine (`setHidden` then mark) is idempotent too.
- **Close paths.** «بعدين» is a plain `pop()` guarded by `canPop`. «تخطّي» moves to the next item without saving or marking, and on the last item it closes. The error state has a close button.
- **Error messages.** `linked`, `invalid` (currency vs name), `currencyMismatch`, `notFound`/`merged`, `SettingsException`, and generic only for unknown errors. All strings exist in both ARBs.
- **Default name.** I read `englishShortName` against all 65 registry institutions. Every English name is at most 25 characters. Combined names (`KFH / AUB`, `Bank NXT / aiBANK`, `Souhoola / Aman`, `OneBank / Yalla`, `myfawry / Klivvr`, `e& money / Etisalat Cash`) take the first part. `nbe` becomes `NBE`. The tail is clipped to 30 runes. The user's own label is kept, and an unknown institution keeps its label.
- **Chips.** `ZChip` is untouched. The chips now sit in a `ZCard` (surface), which is the theme's chip-on-surface rule, in light and True Black.

### Findings
1. **minor** — `account_review_providers.dart:~123-130` (`save`). The currency write runs before the label/kind update and before `linkCard`. A later failure leaves the new currency committed. Concrete input: card moved to USD and linked to an EGP account throws `currencyMismatch`. The message is right, but the card is now USD even if the user presses «تخطّي». Not a loop, and a retry or switching the currency back fixes it. Fix: link-validate first or do the whole save in one transaction. Follow-up FU-428.
2. **nit** — `account_review_screen.dart` `_messageFor`: `invalid` shows «currency blocked» whenever the currency was changed, even if the invalid part is the label. Unreachable today because the UI guards an empty name.
3. **nit** — `settings_keys.dart` `_accountIdPattern`: `dotAll` lets control characters and newlines into an `inst:` id. Ids are already trusted app input, so there is no practical risk.
4. **nit** — Skip on the last item closes the flow silently. This matches the task's stated assumption.

### Follow-ups
- FU-428: make the review `save` atomic, or validate the link before writing the currency (finding 1). Owner: next accounts task.
