// T-391: Riverpod wiring of the fees read model. Reads happen on the DB
// isolate; nothing is sent anywhere. The radar follows the shared chart
// period (D-82).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../budget/application/budget_providers.dart'
    show paydayScheduleProvider, transactionsChangedProvider;
import '../../budget/application/cycle_app_wiring.dart'
    show domainEventBusProvider;
import '../../insights/application/chart_period_providers.dart';
import '../domain/fees_models.dart';
import 'fees_repository.dart';

/// The repository; rebuilt never, but readers refresh on
/// [feesChangedProvider].
final feesRepositoryProvider = FutureProvider<FeesRepository>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  return FeesRepository(
    db,
    nowMs: () => DateTime.now().millisecondsSinceEpoch,
    loadSchedule: () => ref.read(paydayScheduleProvider.future),
    events: ref.watch(domainEventBusProvider),
  );
}, name: 'feesRepositoryProvider');

/// Raised after the user marks, unmarks or retypes a fee: that write changes
/// no spend total, so it publishes no `TransactionsChanged`.
class FeesBump extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final feesBumpProvider = NotifierProvider<FeesBump, int>(
  FeesBump.new,
  name: 'feesBumpProvider',
);

/// Bumps when a transaction changes (ingest, edit, delete) or a fee choice is
/// written.
final feesVersionProvider = StreamProvider<int>((ref) async* {
  var n = ref.watch(feesBumpProvider) * 1000000;
  yield n;
  await for (final _ in ref.watch(transactionsChangedProvider)) {
    yield ++n;
  }
}, name: 'feesVersionProvider');

/// Currencies with a fee in the chosen period.
final feesCurrenciesProvider = FutureProvider<List<Currency>>((ref) async {
  ref.watch(feesVersionProvider);
  final resolved = await ref.watch(chartsResolvedPeriodProvider.future);
  final repo = await ref.watch(feesRepositoryProvider.future);
  return repo.currencies(resolved.period.from, resolved.period.to);
}, name: 'feesCurrenciesProvider');

/// The fees of [code] in the chosen period, with the previous period's total.
final feesSummaryProvider = FutureProvider.family<FeesSummary, String>((
  ref,
  code,
) async {
  ref.watch(feesVersionProvider);
  final resolved = await ref.watch(chartsResolvedPeriodProvider.future);
  final repo = await ref.watch(feesRepositoryProvider.future);
  final currency = Currency.of(code);
  final now = await repo.entries(
    currency,
    resolved.period.from,
    resolved.period.to,
  );
  final before = await repo.entries(
    currency,
    resolved.previous.from,
    resolved.previous.to,
  );
  final prev = before.isEmpty ? null : summarizeFees(currency, before).total;
  return summarizeFees(currency, now, previousTotal: prev);
}, name: 'feesSummaryProvider');

/// A fee has been found in [code] at any time.
final anyFeeProvider = FutureProvider.family<bool, String>((ref, code) async {
  ref.watch(feesVersionProvider);
  final repo = await ref.watch(feesRepositoryProvider.future);
  return repo.anyFee(Currency.of(code));
}, name: 'anyFeeProvider');

/// The fee info of one transaction for S-12.
final txnFeeInfoProvider = FutureProvider.autoDispose
    .family<TxnFeeInfo?, String>((ref, id) async {
      ref.watch(feesVersionProvider);
      final repo = await ref.watch(feesRepositoryProvider.future);
      return repo.infoOf(id);
    }, name: 'txnFeeInfoProvider');

/// Whether S-12 offers "Mark as a fee" for one transaction (M-1).
final feeMarkableProvider = FutureProvider.autoDispose.family<bool, String>((
  ref,
  id,
) async {
  ref.watch(feesVersionProvider);
  final repo = await ref.watch(feesRepositoryProvider.future);
  return repo.canMarkAsFee(id);
}, name: 'feeMarkableProvider');
