// T-395 (FU-517): the "recap ready" alarm is cancelled when its recap is
// opened, when the running cycle stops qualifying, and after a payday change;
// a TransactionsChanged event re-checks it. Synthetic data only.
//  AC cancel on seen ................ 'opening a recap cancels its alarm'
//  AC cancel when not qualifying .... 'deleting days ...'
//  AC cancel on payday change ....... 'a payday change ...'
//  AC re-check on changes ........... 'a TransactionsChanged event ...'

import 'dart:async';

import 'package:drift/drift.dart' show ComparableExpr;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/db/daos/recaps_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_ports.dart'
    show LocalZone;
import 'package:zaghlol/features/notifications/application/notification_providers.dart';
import 'package:zaghlol/features/notifications/data/notification_service.dart';
import 'package:zaghlol/features/notifications/domain/notification_types.dart';
import 'package:zaghlol/features/notifications/domain/quiet_hours.dart';
import 'package:zaghlol/features/recap/application/recap_view_providers.dart';
import 'package:zaghlol/features/recap/data/recap_builder.dart';
import 'package:zaghlol/features/recap/data/recap_notice.dart';
import 'package:zaghlol/features/recap/data/recap_providers.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart'
    show clockProvider;
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

class _Zone implements LocalZone {
  @override
  int offsetAtInstant(int utcMs) => 120;
  @override
  int offsetAtWallClock(DateTime wallClock) => 120;
}

class _Gw implements NotificationGateway {
  final scheduled = <PlatformNotification>[];
  final cancelled = <int>[];
  @override
  Future<void> show(PlatformNotification n) async {}
  @override
  Future<void> schedule(PlatformNotification n) async => scheduled.add(n);
  @override
  Future<void> cancelScheduled() async {}
  @override
  Future<void> cancel(int id) async => cancelled.add(id);
}

NotificationService service(NotificationGateway gw, DateTime now) =>
    NotificationService(
      gateway: gw,
      now: () => now,
      loadPrefs: () async => const NotificationPrefs(
        typeEnabled: _on,
        quietHours: QuietHours(enabled: false, startMin: 0, endMin: 0),
        hideAmounts: false,
      ),
      markFired: ({
        required kind,
        required subjectId,
        required periodKey,
        required threshold,
        required at,
      }) async => true,
      unmarkFired: ({
        required kind,
        required subjectId,
        required periodKey,
        required threshold,
      }) async {},
    );

bool _on(NotificationType t) => true;

int idOf(String periodKey) => NotificationService.idFor(
  type: NotificationType.monthlyRecap,
  subjectId: recapNoticeSubject,
  periodKey: periodKey,
);

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late int now;
  late int payday;
  late SettingsRepository settings;
  late _Gw gw;
  late StreamController<TransactionsChanged> changes;
  late ProviderContainer container;
  var seq = 0;

  setUpAll(initDateFormatting);

  RecapBuilder builder() => RecapBuilder(
    db: db,
    cycles: CycleRepository(db, nowUtcMs: () => now, zone: _Zone()),
    settings: settings,
    schedule: () async => PaydaySchedule.single(payday),
    goalEntries: (_) async => const {},
    nowMs: () => now,
    zone: _Zone(),
    enabled: true,
  );

  Future<void> tx(int when) => db
      .into(db.transactions)
      .insert(
        txn(
          'x${seq++}',
          accountId: 'acc1',
          amountMinor: 1000,
          currency: 'EGP',
          direction: 'expense',
          occurredAt: when,
        ),
      );

  /// One expense on each of the [days] days of [month] 2026.
  Future<void> days(int month, int days) async {
    for (var d = 1; d <= days; d++) {
      await tx(at(2026, month, d));
    }
  }

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    now = at(2026, 12, 1);
    payday = 1;
    seq = 0;
    gw = _Gw();
    changes = StreamController<TransactionsChanged>.broadcast();
    settings = SettingsRepository(SettingsDao(db), nowMs: () => now);
    await db.into(db.accounts).insert(account('acc1'));
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) async => db),
        primaryCurrencyProvider.overrideWith(
          (ref) => Stream.value(Currency.of('EGP')),
        ),
        settingsRepositoryProvider.overrideWith((ref) async => settings),
        recapBuilderProvider.overrideWith((ref) async => builder()),
        notificationServiceProvider.overrideWith(
          (ref) async => service(gw, DateTime(2026, 11, 20, 12)),
        ),
        clockProvider.overrideWithValue(
          () => DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
        ),
        transactionsChangedProvider.overrideWithValue(changes.stream),
      ],
    );
    // Stream providers only run while something listens (Riverpod 3).
    container.listen(recapPeriodsProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await changes.close();
    await edb.close();
  });

  test(
    'the list follows the builder: empty first, then the new recap',
    () async {
      await days(11, 14);
      expect(await container.read(recapPeriodsProvider.future), isEmpty);

      await container.read(recapResumeProvider)();

      final list = await container.read(recapPeriodsProvider.future);
      expect(list.single.periodStart, '2026-11-01');
    },
  );

  test('opening a recap cancels its alarm, once', () async {
    await days(11, 14);
    await builder().run();
    final entries = await container.read(recapPeriodsProvider.future);
    final e = entries.single.entries.single;
    expect(e.seen, isFalse);

    await markRecapSeenFor(container, e);
    expect(gw.cancelled, [idOf('2026-11-01')]);
    final row = (await RecapsDao(db).all()).single;
    expect(row.seenAt, isNotNull);

    final again = (await container.read(recapPeriodsProvider.future))
        .single
        .entries
        .single;
    expect(again.seen, isTrue, reason: 'the list reloaded');
    await markRecapSeenFor(container, again);
    expect(gw.cancelled, hasLength(1), reason: 'seen recaps do nothing');
  });

  test(
    'a running cycle that qualifies gets its alarm and is remembered',
    () async {
      now = at(2026, 12, 20);
      await days(12, 14);
      await container.read(recapNoticeSyncProvider)();
      expect(gw.scheduled, hasLength(1));
      expect(gw.scheduled.single.id, idOf('2026-12-01'));
      expect(await settings.get(Settings.recapNoticePeriod), '2026-12-01');
    },
  );

  test(
    'deleting days so the cycle no longer qualifies cancels the alarm',
    () async {
      now = at(2026, 12, 20);
      await days(12, 14);
      final sync = container.read(recapNoticeSyncProvider);
      await sync();
      expect(gw.cancelled, isEmpty);

      await (db.delete(
        db.transactions,
      )..where((t) => t.occurredAt.isBiggerOrEqualValue(at(2026, 12, 5)))).go();
      await sync();
      expect(gw.cancelled, [idOf('2026-12-01')]);
      expect(gw.scheduled, hasLength(1), reason: 'nothing new scheduled');
      expect(await settings.get(Settings.recapNoticePeriod), '');
    },
  );

  test('a payday change cancels the alarm of the old cycle', () async {
    now = at(2026, 12, 20);
    await days(12, 14);
    final sync = container.read(recapNoticeSyncProvider);
    await sync();
    expect(gw.scheduled.single.id, idOf('2026-12-01'));

    payday = 15; // the running cycle is now 15 Dec - 14 Jan
    await tx(at(2026, 12, 18));
    for (var d = 15; d <= 20; d++) {
      await tx(at(2026, 12, d));
    }
    await sync();
    expect(gw.cancelled, contains(idOf('2026-12-01')));
    final running = await builder().runningCycle();
    expect(running.key, isNot('2026-12-01'));
    expect(gw.scheduled, hasLength(1), reason: 'the new cycle has 6 days');
    expect(await settings.get(Settings.recapNoticePeriod), '');
  });

  test('a TransactionsChanged event re-checks the alarm', () async {
    now = at(2026, 12, 20);
    await days(12, 14);
    container.read(recapNoticeWiringProvider);
    await container.read(recapNoticeSyncProvider)();
    gw.cancelled.clear();

    await (db.delete(db.transactions)).go();
    changes.add(TransactionsChanged(accountIds: ['acc1'], cycleKeys: []));
    for (var i = 0; i < 50 && gw.cancelled.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(gw.cancelled, [idOf('2026-12-01')]);
  });
}
