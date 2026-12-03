// T-386: Riverpod wiring for goals, and the one helper every daily-figure
// caller uses to read the set-aside amount.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/misc_daos.dart' show DiagLevel;
import '../../../core/logging/diag_event.dart';
import '../../../core/logging/diag_logger.dart';
import '../../budget/application/budget_providers.dart';
import '../../budget/application/cycle_app_wiring.dart';
import '../../transactions/data/transactions_providers.dart'
    show clockProvider, idGeneratorProvider;
import '../../transactions/application/bulk_edit.dart' show SetCategory;
import '../../transactions/presentation/list/txn_list_providers.dart'
    show bulkEditUseCaseProvider;
import '../domain/gate.dart';
import 'goals_repository.dart';

/// ADR-028: the local switch. Tests override it.
final goalsEnabledProvider = Provider<bool>(
  (ref) => GoalsGate.enabled,
  name: 'goalsEnabledProvider',
);

/// Bumped after any goal or entry change; readers of the daily figure watch it.
final goalsDataVersionProvider = NotifierProvider<GoalsDataVersion, int>(
  GoalsDataVersion.new,
  name: 'goalsDataVersionProvider',
);

class GoalsDataVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final goalsRepositoryProvider = FutureProvider<GoalsRepository>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final bulk = await ref.watch(bulkEditUseCaseProvider.future);
  final zone = ref.watch(localZoneProvider);
  final clock = ref.watch(clockProvider);
  final logger = await ref.watch(diagLoggerProvider.future);
  final version = ref.read(goalsDataVersionProvider.notifier);
  final cycles = ref.read(cycleDataVersionProvider.notifier);
  return GoalsRepository(
    db,
    nowMs: () => clock().toUtc().millisecondsSinceEpoch,
    newId: ref.watch(idGeneratorProvider),
    offsetMinAt: zone.offsetAtInstant,
    enabled: ref.watch(goalsEnabledProvider),
    recategorize: (txnId, categoryId) async {
      await bulk.apply({txnId}, SetCategory(categoryId));
    },
    onChanged: () {
      version.bump();
      cycles.bump();
    },
    onEvent: (code) =>
        logger.record(DiagEvent(level: DiagLevel.info, code: code)),
  );
}, name: 'goalsRepositoryProvider');

/// The set-aside per currency for [cycle]: the one value Home, the budget
/// screen, the widget and Ask all read (BR-GOAL-01). Re-evaluated when goals
/// change.
Future<Map<Currency, Money>> readSetAside(Ref ref, Cycle cycle) async {
  ref.watch(goalsDataVersionProvider);
  ref.watch(cycleDataVersionProvider);
  final repo = await ref.watch(goalsRepositoryProvider.future);
  return repo.setAsideByCurrency(cycle);
}
