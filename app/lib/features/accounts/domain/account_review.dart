// T-311 (D-99): the pure rules of the one-by-one review after the SMS import
// (design note in docs/04-tasks/tasks/T-311.md). Pure Dart: no Flutter, no
// Drift. Nothing here logs; labels and last-4 digits are financial data.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import 'account.dart';
import 'card_link.dart';

/// Accounts created before this day are not queued for review: they existed
/// before the review flow did, and nagging about them would be noise. A fixed
/// day (not a per-creation hook) keeps the rule pure and testable.
final DateTime accountReviewSince = DateTime.utc(2026, 11, 30);

/// The accounts still waiting for the user, oldest first. A live (not merged,
/// not hidden, not cash) account created on or after [since] whose id is not
/// in [done].
List<Account> pendingReview(
  Iterable<Account> accounts,
  Set<String> done, {
  DateTime? since,
}) {
  final from = since ?? accountReviewSince;
  return [
    for (final a in accounts)
      if (!a.isMerged &&
          !a.isHidden &&
          a.kind != AccountKind.cash &&
          !a.isDefaultCash &&
          !done.contains(a.id) &&
          !a.createdAt.isBefore(from))
        a,
  ];
}

/// What the review step shows about an account, from its stored
/// transactions (the raw messages are never kept).
final class ReviewFacts {
  const ReviewFacts({
    this.txnCount = 0,
    this.lastAt,
    this.foreignCodes = const {},
    this.hasOwnBalance = false,
  });

  /// Live stored transactions on the account.
  final int txnCount;

  /// UTC time of the newest one.
  final DateTime? lastAt;

  /// Currencies other than the account's that its purchases were made in
  /// (the original amount's currency); they count in the billing currency.
  final Set<String> foreignCodes;

  /// A stored balance exists (it is in the account's own currency).
  final bool hasOwnBalance;

  bool get hasForeign => foreignCodes.isNotEmpty;
}

/// Facts from the newest stored transactions of an account billed in
/// [billing]. [txnCount] is the full count; [recent] only needs the newest
/// page.
ReviewFacts reviewFactsOf({
  required int txnCount,
  required Iterable<({DateTime at, Currency billed, Currency? original})>
  recent,
  required Currency billing,
}) {
  DateTime? last;
  final foreign = <String>{};
  for (final t in recent) {
    if (last == null || t.at.isAfter(last)) last = t.at;
    final o = t.original;
    if (o != null && o != billing) foreign.add(o.code);
    if (t.billed != billing) foreign.add(t.billed.code);
  }
  return ReviewFacts(txnCount: txnCount, lastAt: last, foreignCodes: foreign);
}

/// The card to ask about: the first link target on the same bank and in the
/// same currency as the card. Never applied by itself (T-250).
LinkTarget? suggestedLink(List<LinkTarget> targets, Currency currency) {
  for (final t in targets) {
    if (t.isSuggestion && t.account.defaultCurrency == currency) return t;
  }
  return null;
}

/// What the user decided on one step.
final class ReviewDecision {
  const ReviewDecision({
    required this.label,
    required this.kind,
    required this.currency,
    this.linkToId,
  });

  final String label;
  final AccountKind kind;
  final Currency currency;

  /// A bank account to link this debit card to; only set by the user's tap.
  final String? linkToId;
}

/// Whether the account's billing currency may be re-labelled: not with a
/// credit limit (it is in the old currency) and not while linked or holding
/// linked cards (T-266).
bool canRelabelCurrency(Account a, {required bool holdsLinkedCards}) =>
    a.creditLimit == null && !a.isLinked && !holdsLinkedCards;

/// The card as it would be after a retype, for ranking link targets before
/// the retype is saved.
Account asKind(Account a, AccountKind kind, Currency currency) => Account(
  id: a.id,
  kind: kind,
  label: a.label,
  defaultCurrency: currency,
  isHidden: a.isHidden,
  isDefaultCash: a.isDefaultCash,
  createdAt: a.createdAt,
  updatedAt: a.updatedAt,
  institutionCode: a.institutionCode,
  last4: a.last4,
  creditLimit: a.creditLimit,
  statementDueDay: a.statementDueDay,
  mergedIntoId: a.mergedIntoId,
  linkedAccountId: a.linkedAccountId,
);
