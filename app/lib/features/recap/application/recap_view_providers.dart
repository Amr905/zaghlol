// T-395 (S-28): what the recap screens read. Rows come from the recaps table
// (T-381); a row whose payload cannot be read is left out, never shown half.
// Nothing here logs.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database_providers.dart';
import '../../../core/db/daos/catalog_dao.dart';
import '../../../core/db/daos/recaps_dao.dart';
import '../../../core/settings/settings_providers.dart';
import '../../notifications/application/notification_providers.dart';
import '../../transactions/data/transactions_providers.dart' show clockProvider;
import '../data/recap_notice.dart';
import '../domain/recap_figures.dart';

/// One stored recap: a period in one currency.
final class RecapEntry {
  const RecapEntry({
    required this.periodStart,
    required this.currency,
    required this.payload,
    required this.seenAt,
  });

  /// `YYYY-MM-DD`, the first day of the recap's cycle.
  final String periodStart;
  final Currency currency;
  final RecapPayload payload;
  final int? seenAt;

  bool get seen => seenAt != null;
}

/// The recaps of one period, primary currency first (FR-RCP-06).
final class RecapPeriod {
  const RecapPeriod(this.periodStart, this.entries);
  final String periodStart;
  final List<RecapEntry> entries;

  bool get seen => entries.every((e) => e.seen);
}

/// Orders [entries] newest period first, and within a period the [primary]
/// currency first, then by code. Pure, for tests.
List<RecapPeriod> groupRecapPeriods(
  Iterable<RecapEntry> entries,
  Currency? primary,
) {
  final by = <String, List<RecapEntry>>{};
  for (final e in entries) {
    (by[e.periodStart] ??= []).add(e);
  }
  final keys = by.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final k in keys)
      RecapPeriod(
        k,
        by[k]!..sort((a, b) {
          if (a.currency == primary && b.currency != primary) return -1;
          if (b.currency == primary && a.currency != primary) return 1;
          return a.currency.code.compareTo(b.currency.code);
        }),
      ),
  ];
}

final recapPeriodsProvider = FutureProvider<List<RecapPeriod>>((ref) async {
  final db = await ref.watch(appDatabaseProvider.future);
  final primary = ref.watch(primaryCurrencyProvider).value;
  final rows = await RecapsDao(db).all();
  final out = <RecapEntry>[];
  for (final r in rows) {
    try {
      final payload = RecapPayload.tryFromJson(
        recapPayloadOf(r),
        Currency.of(r.currency),
      );
      if (payload == null) continue;
      out.add(
        RecapEntry(
          periodStart: r.periodStart,
          currency: Currency.of(r.currency),
          payload: payload,
          seenAt: r.seenAt,
        ),
      );
    } on Object {
      continue;
    }
  }
  return groupRecapPeriods(out, primary);
}, name: 'recapPeriodsProvider');

/// The display name of a merchant key of a payload (`c:<catalog id>` or
/// `n:<normalised name>`); null when it cannot be resolved.
final recapMerchantNameProvider =
    FutureProvider.family<String?, ({String key, String lang})>((ref, q) async {
      final key = q.key;
      if (key.startsWith('n:')) return key.substring(2);
      if (!key.startsWith('c:')) return null;
      final id = int.tryParse(key.substring(2));
      if (id == null) return null;
      final db = await ref.watch(appDatabaseProvider.future);
      final row = await CatalogDao(db).merchantById(id);
      if (row == null) return null;
      final name = q.lang == 'ar' ? row.nameAr : row.nameEn;
      return name == null || name.isEmpty ? row.canonical : name;
    }, name: 'recapMerchantNameProvider');

/// Marks a recap seen (first time only), drops its "recap ready" alarm and
/// refreshes the lists. Never throws: a failure leaves it unseen. A provider
/// so tests can replace it.
final recapMarkSeenProvider = Provider<Future<void> Function(RecapEntry)>((
  ref,
) {
  return (entry) async {
    if (entry.seen) return;
    try {
      final db = await ref.read(appDatabaseProvider.future);
      final at = ref.read(clockProvider)().toUtc().millisecondsSinceEpoch;
      await RecapsDao(db).markSeen(entry.periodStart, entry.currency, at: at);
      ref.invalidate(recapPeriodsProvider);
      final notifications = await ref.read(notificationServiceProvider.future);
      await cancelRecapNotice(
        notifications: notifications,
        periodKey: entry.periodStart,
      );
    } on Object {
      // Stays unseen; the banner and the list show it again.
    }
  };
}, name: 'recapMarkSeenProvider');

Future<void> markRecapSeen(WidgetRef ref, RecapEntry entry) =>
    ref.read(recapMarkSeenProvider)(entry);

/// For code with a `ProviderContainer` rather than a `WidgetRef` (tests).
Future<void> markRecapSeenFor(ProviderContainer container, RecapEntry entry) =>
    container.read(recapMarkSeenProvider)(entry);
