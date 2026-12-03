// T-386 (FU-488): the one place that maps the domain entry kind to the stored
// code. The domain says `transaction`; the table says `txn`.

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/daos/goal_entries_dao.dart';

String goalEntryKindCode(GoalEntryKind kind) => switch (kind) {
  GoalEntryKind.manual => GoalEntryKindCode.manual,
  GoalEntryKind.transaction => GoalEntryKindCode.txn,
  GoalEntryKind.withdraw => GoalEntryKindCode.withdraw,
};

/// Null for a code this version does not know (such a row is skipped, never
/// guessed).
GoalEntryKind? goalEntryKindOf(String code) => switch (code) {
  GoalEntryKindCode.manual => GoalEntryKind.manual,
  GoalEntryKindCode.txn => GoalEntryKind.transaction,
  GoalEntryKindCode.withdraw => GoalEntryKind.withdraw,
  _ => null,
};
