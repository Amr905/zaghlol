# Future plans — features kept for a later release

| | |
|---|---|
| Document | `docs/01-requirements/future-plans.md` |
| Date | 2026-12-03 |
| Decision | D-108 (`plan-ahead.md`): these five items were proposed, liked, and **deferred**. They are out of scope today (OOS-20…24). |
| Mockups | Proposals canvas — https://claude.ai/artifact/MVEPYaqqn31cYR4KD5yxfG (artboards 2, 6, 8, O4a and O4b) |

Nothing here is a requirement yet. When a feature is picked up, it goes through the normal path: SRS change → design → technical spec → tasks. All of them keep the product rules: financial data stays on the phone, Zaghlol never moves money, Egyptian colloquial copy, amounts per currency.

---

## FP-01 · Gameya ledger — «دفتر الجمعية»

**What it is.** A proper record of a gameya (rotating savings circle): monthly instalment, number of members, the order of turns, whose turn it is this month, and the month the user collects.

**Today.** A gameya is only a manually entered instalment row (FR-SUB-03, A-17).

**What it would add**
- Turn order with each month marked collected / this month / upcoming, and the user's own turn highlighted.
- The user's monthly instalment marked paid automatically when a matching transfer is captured (same idea as FR-SUB-05).
- Reminder before each instalment; a note before the user's payout month.
- The payout can be pointed at a savings goal (FR-GOAL, D-102).
- Several gameyas at once.

**Limits to keep**
- A ledger only: no collecting, holding or transferring money (OOS-04).
- Members are first names typed by the user and stay on the phone; no contacts permission, no invitations, no shared view (OOS-02).

**Depends on.** Savings goals (D-102) for the payout link; self-transfer and reimbursement matching (§7.9).

**Questions to settle when picked up**
- Is the payout income, or a transfer of the user's own savings? (It affects cycle income and the 50/30/20 chart.)
- Does the user's instalment count as Savings or Obligations?
- Swapped turns, a member who drops out, a gameya the user runs for others.

---

## FP-02 · "Can I afford it?" — «أقدر أشتريه؟»

**What it is.** A new kind of question in Ask Zaghlol. The user gives a price; Zaghlol compares three paths with the user's own numbers: pay cash now, pay in instalments, or save for it.

**What it would show**
- Cash now: what is left until payday, and the effect on savings goals.
- Instalments: the new safe daily spend and the number of running instalments. The monthly instalment is **typed by the user** (the shop's figure) — Zaghlol does not invent interest rates or offers.
- Save for it: the amount per cycle and the month it is reached, with a one-tap "make it a goal".

**Limits to keep**
- Rules and templates only, no language model (D-06, OOS-05).
- A calculation, not advice: standard-Arabic disclaimer, no named lenders, shops or products (as D-38), never a made-up number (FR-CHAT-03).

**Depends on.** Savings goals (D-102) and the forecast (D-103); the chat intent engine (FR-CHAT-01).

**Questions to settle when picked up**
- Wording of the verdict so it never shames or pushes debt.
- Whether it is Free or part of Gold's deeper coaching.

---

## FP-03 · IOU ledger — «ليك وعليك»

**What it is.** A per-person record of money lent and borrowed, beyond bill splits: "owed to you" and "you owe", with the reason and the date.

**Today.** Splits and reimbursements exist per expense (§7.9, FR-XFR-04…09); there is no running balance per person and no plain loans.

**What it would add**
- Two totals (owed to you / you owe), per currency, and a list of people.
- A loan given or taken is not spending and not income.
- When an incoming transfer from that person is captured, Zaghlol offers to close the debt with it (builds on reimbursements, D-20).
- A polite ready-made reminder the **user** sends from the share sheet; Zaghlol sends nothing itself.

**Limits to keep**
- People are names typed by the user, stored only on the phone; no contacts permission.
- Excluded from merchant contributions (BR-SYNC-04 already excludes person-to-person transfers).

**Depends on.** Reimbursement matching (FR-XFR-06…09); person recognition in transfers (BR-CAT-03).

**Questions to settle when picked up**
- How loans show in net worth («اللي حيلتك كله»): as an asset / liability or outside it.
- How existing split shares appear in the ledger without being counted twice.
- Whether money owed counts for Zakah when that flag is on (needs the scholar review, BR-ZAK-05).

---

## FP-04 · iPhone: test message — «نجرّب مع بعض»

**What it is.** A step in iPhone capture setup where the user sends themselves a test message and watches three checks turn green: message arrived, Shortcut ran, Zaghlol received it. It proves the setup works straight away instead of waiting for the next real bank message.

**Today.** The setup checker (FR-ING-I-06/07) can say whether the automations exist; when it cannot tell, it says "we'll know when a bank message arrives".

**What it would add**
- A ready-made test text containing one of the Shortcut's keywords, clearly marked as a test.
- Live status of the three checks, with «صلّحها» help when one fails.
- The test message is never stored as a transaction and never counts in any total.

**Limits to keep**
- iOS does not let an app send an SMS by itself: the app can only open Messages with the text filled in, and the user taps send.
- No phone number is collected or stored by Zaghlol.

**Feasibility to prove first (spike)**
- Does a message the user sends to their own number trigger a Shortcuts "Message contains" automation on the supported iOS versions (iOS 17+, D-43)? If not, the idea needs another trigger (e.g. a helper Shortcut the user runs once).
- Behaviour with iMessage vs SMS, and with dual SIM.

**Depends on.** iOS capture channels (D-39, ADR-006), the setup checker.

---

## FP-05 · iPhone: first statement import free — «أول كشف حساب هدية»

**What it is.** During iPhone onboarding, one bank-statement import at no charge, so an iPhone user starts with history the way an Android user does after the SMS scan.

**Today.** Statement import is a Gold feature (§5.2, FR-EXP-06); PDF import covers CIB, NBE, QNB and Banque Misr (OOS-12). iPhone users start with an empty app.

**What it would add**
- An onboarding step offering one free import, with the usual summary before importing (duplicates skipped, ignored cards skipped).
- After the free one, import returns to Gold.

**Limits to keep**
- The file is read on the phone only and never uploaded.
- The free allowance must not be re-usable by reinstalling in a way that undermines Gold; it also must not need an account (FR-ONB-02).

**Questions to settle when picked up**
- Pricing: is one free import the right gift, and is it iPhone-only or for everyone (Android users with a new bank would ask for it too)?
- How "one" is counted: one file, one account, or one period (e.g. up to 6 months, matching the Android scan depth A-11)?
- Where the allowance is recorded so it survives reinstall without sending financial data to the backend (BR-SYNC-03).

**Depends on.** Statement import (FR-EXP-06), entitlements (§7.19).

---

## Suggested order
1. **IOU ledger** — smallest step from what exists (reimbursements).
2. **Gameya ledger** — once savings goals have shipped.
3. **"Can I afford it?"** — once goals and the forecast have shipped and their numbers are trusted.
4. **iPhone test message** — after the feasibility spike; it directly helps iPhone activation.
5. **iPhone first statement free** — a pricing decision first, then small to build.
