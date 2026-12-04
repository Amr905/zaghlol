// T-394: the recap builder against an encrypted database, and its
// notification. Synthetic data only. Acceptance map: < 14 days no row and no
// notification; payload without text; hidden accounts not counted; empty and
// first month; two currencies; cycle boundary; idempotence; gate; 12 kept.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/recaps_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/budget/data/cycle_repository.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_ports.dart'
    show LocalZone;
import 'package:zaghlol/features/notifications/data/notification_service.dart';
import 'package:zaghlol/features/notifications/domain/notification_types.dart';
import 'package:zaghlol/features/notifications/domain/quiet_hours.dart';
import 'package:zaghlol/features/recap/data/recap_builder.dart';
import 'package:zaghlol/features/recap/data/recap_notice.dart';
import 'package:zaghlol/features/recap/domain/recap_figures.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');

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

NotificationService service(
  NotificationGateway gw, {
  bool on = true,
  bool hide = false,
  DateTime? now,
}) => NotificationService(
  gateway: gw,
  now: () => now ?? DateTime(2026, 11, 20, 12),
  loadPrefs: () async => NotificationPrefs(
    typeEnabled: (t) => t != NotificationType.monthlyRecap || on,
    quietHours: const QuietHours(enabled: false, startMin: 0, endMin: 0),
    hideAmounts: hide,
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

void main() {
  late EncryptedDb edb;
  late AppDatabase db;
  late int now;
  late int payday;
  late SettingsRepository settings;
  late Map<Currency, Money> goals;
  late RecapsDao recaps;

  RecapBuilder make({bool enabled = true}) => RecapBuilder(
    db: db,
    cycles: CycleRepository(db, nowUtcMs: () => now, zone: _Zone()),
    settings: settings,
    schedule: () async => PaydaySchedule.single(payday),
    goalEntries: (_) async => goals,
    nowMs: () => now,
    zone: _Zone(),
    enabled: enabled,
  );

  var seq = 0;
  Future<void> tx(
    int when, {
    int amount = 1000,
    String currency = 'EGP',
    String direction = 'expense',
    String account = 'acc1',
    String? norm,
    int? catalogId,
    String? category,
    bool internal = false,
  }) => db
      .into(db.transactions)
      .insert(
        txn(
          'x${seq++}',
          accountId: account,
          amountMinor: amount,
          currency: currency,
          direction: direction,
          merchantNorm: norm,
          occurredAt: when,
        ).copyWith(
          catalogMerchantId: Value(catalogId),
          categoryId: Value(category),
          isInternal: Value(internal ? 1 : 0),
        ),
      );

  /// One expense on each of [days] days of November 2026.
  Future<void> novDays(
    int days, {
    String currency = 'EGP',
    String? norm,
  }) async {
    for (var d = 1; d <= days; d++) {
      await tx(at(2026, 11, d), currency: currency, norm: norm);
    }
  }

  Future<List<RecapRow>> rows() => recaps.all();
  Map<String, Object?> payloadOf(RecapRow r) => recapPayloadOf(r);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    db = edb.db;
    recaps = RecapsDao(db);
    now = at(2026, 12, 1); // Dec 1 local: November has just ended
    payday = 1;
    seq = 0;
    goals = const {};
    settings = SettingsRepository(SettingsDao(db), nowMs: () => now);
    await db.into(db.accounts).insert(account('acc1'));
  });
  tearDown(() => edb.close());

  group('building', () {
    test('14 days of data: one row with the figures', () async {
      await tx(at(2026, 11, 2), amount: 200000, direction: 'income');
      await novDays(14);
      goals = {egp: Money(egp, 4000)};
      final r = await make().run();
      expect(r.cycleStart, '2026-11-01');
      expect(r.built, [egp]);
      final all = await rows();
      expect(all, hasLength(1));
      expect(all.single.periodStart, '2026-11-01');
      expect(all.single.currency, 'EGP');
      expect(all.single.seenAt, isNull);
      final p = RecapPayload.tryFromJson(payloadOf(all.single), egp)!;
      expect(p.cycleEnd, CivilDate(2026, 11, 30));
      expect(p.figures.income, Money(egp, 200000));
      expect(p.figures.netSpend, Money(egp, 14000));
      expect(p.figures.savedBps, 9300);
      expect(p.figures.daysWithData, 14);
      expect(p.figures.goalEntriesTotal, Money(egp, 4000));
      expect(p.figures.overBudget, isFalse);
      expect(p.figures.previousBestSavedBps, isNull); // first month
      expect(await settings.get(Settings.recapBuiltThrough), '2026-11-01');
    });

    test('13 days: no row; the cycle is still marked handled', () async {
      await novDays(13);
      final r = await make().run();
      expect(r.built, isEmpty);
      expect(await rows(), isEmpty);
      expect(await settings.get(Settings.recapBuiltThrough), '2026-11-01');
    });

    test('empty month: no row, no error', () async {
      final r = await make().run();
      expect(r.cycleStart, '2026-11-01');
      expect(await rows(), isEmpty);
    });

    test('payload holds no rendered text, only figures and ids', () async {
      await novDays(15, norm: 'synthetic mart');
      await make().run();
      final json = payloadOf((await rows()).single);
      expect(json.keys.toSet(), {
        'v', 'end', 'income', 'spend', 'over', 'days', 'saved_bps', //
        'best_bps', 'merchant', 'visits', 'weekday', 'cat', 'cat_bps', 'goals',
      });
      expect(json['merchant'], 'n:synthetic mart');
      expect(json['visits'], 15);
      expect(json['saved_bps'], isNull); // no income
      for (final v in json.values) {
        expect(v is num || v is bool || v == null || v is String, isTrue);
      }
      expect(jsonEncode(json).length, lessThan(16384));
    });

    test('catalog id wins over the name; unnamed rows are skipped', () async {
      for (var d = 1; d <= 14; d++) {
        await tx(at(2026, 11, d), norm: 'a', catalogId: 42);
      }
      await tx(at(2026, 11, 20));
      await make().run();
      final json = payloadOf((await rows()).single);
      expect(json['merchant'], 'c:42');
      expect(json['visits'], 14);
    });

    test('over the overall budget is recorded', () async {
      await db
          .into(db.budgets)
          .insert(
            BudgetsCompanion.insert(
              id: 'b1',
              currency: 'EGP',
              limitMinor: 10000,
              period: 'cycle',
              createdAt: 0,
            ),
          );
      await novDays(14); // 14000 > 10000
      await make().run();
      final p = RecapPayload.tryFromJson(
        payloadOf((await rows()).single),
        egp,
      )!;
      expect(p.figures.overBudget, isTrue);
    });

    test('category change against the previous cycle', () async {
      const cat = 'cust1';
      await db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: cat,
              nameAr: 'هدايا',
              nameEn: 'Gifts',
              icon: 'gift',
              color: '#FFB86B',
              bucket: 'giving',
              sort: 0,
              isCustom: const Value(1),
            ),
          );
      for (var d = 1; d <= 14; d++) {
        await tx(at(2026, 10, d), category: cat, amount: 1000);
        await tx(at(2026, 11, d), category: cat, amount: 500);
      }
      await make().run();
      final json = payloadOf((await rows()).single);
      expect(json['cat'], cat);
      expect(json['cat_bps'], -5000);
    });

    test('best earlier saved share is carried into the next recap', () async {
      await recaps.insertOnce(
        periodStart: '2026-09-01',
        currency: egp,
        payload: {'v': 1, 'saved_bps': 4000},
        at: 1,
      );
      await recaps.insertOnce(
        periodStart: '2026-10-01',
        currency: egp,
        payload: {'v': 1, 'saved_bps': 1500},
        at: 1,
      );
      await tx(at(2026, 11, 2), amount: 100000, direction: 'income');
      await novDays(14);
      await make().run();
      final json = payloadOf((await rows()).first);
      expect(json['period'], isNull);
      expect(json['best_bps'], 4000);
    });
  });

  group('currencies', () {
    test('each currency qualifies on its own, nothing is summed', () async {
      await novDays(14);
      await novDays(13, currency: 'USD');
      await make().run();
      expect((await rows()).map((r) => r.currency), ['EGP']);
    });

    test('two currencies: two rows with their own figures', () async {
      await tx(at(2026, 11, 3), amount: 50000, direction: 'income');
      await tx(
        at(2026, 11, 3),
        amount: 900,
        direction: 'income',
        currency: 'USD',
      );
      await novDays(14);
      await novDays(14, currency: 'USD');
      goals = {usd: Money(usd, 700)};
      final r = await make().run();
      expect(r.built.toSet(), {egp, usd});
      final byCur = {for (final x in await rows()) x.currency: payloadOf(x)};
      expect(byCur['EGP']!['income'], 50000);
      expect(byCur['USD']!['income'], 900);
      expect(byCur['EGP']!['goals'], isNull);
      expect(byCur['USD']!['goals'], 700);
    });
  });

  group('data rules', () {
    test('hidden accounts are not counted (D-101)', () async {
      await db
          .into(db.accounts)
          .insert(
            account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
          );
      await novDays(8);
      for (var d = 9; d <= 20; d++) {
        await tx(at(2026, 11, d), account: 'hid', amount: 777);
      }
      await make().run();
      expect(await rows(), isEmpty); // only 8 counted days
    });

    test('internal transfers do not make a day with data', () async {
      await novDays(10);
      for (var d = 11; d <= 20; d++) {
        await tx(at(2026, 11, d), internal: true);
      }
      await make().run();
      expect(await rows(), isEmpty);
    });

    test('a deleted transaction is not a day', () async {
      await novDays(14);
      await (db.update(db.transactions)..where((t) => t.id.equals('x0'))).write(
        TransactionsCompanion(deletedAt: Value(now)),
      );
      await make().run();
      expect(await rows(), isEmpty);
    });
  });

  group('cycle boundary', () {
    test(
      'payday 25: the cycle is Nov 25 - Dec 24, by the row local date',
      () async {
        payday = 25;
        now = at(2026, 12, 25); // first day of the new cycle
        // 14 days inside Nov 25 .. Dec 8.
        for (var i = 0; i < 14; i++) {
          await tx(at(2026, 11, 25) + i * 86400000);
        }
        // Dec 24 23:30 local (21:30 UTC): the last day of the cycle.
        await tx(at(2026, 12, 24, 21) + 30 * 60000, amount: 4242);
        // Dec 24 22:30 UTC is Dec 25 00:30 local: next cycle, not counted.
        await tx(at(2026, 12, 24, 22) + 30 * 60000, amount: 9999);
        // Nov 24 local: the cycle before.
        await tx(at(2026, 11, 24), amount: 7777);
        final r = await make().run();
        expect(r.cycleStart, '2026-11-25');
        final p = RecapPayload.tryFromJson(
          payloadOf((await rows()).single),
          egp,
        )!;
        expect(p.cycleEnd, CivilDate(2026, 12, 24));
        expect(p.figures.netSpend.minor, 14 * 1000 + 4242);
        expect(p.figures.daysWithData, 15);
      },
    );

    test('still inside the cycle: it is not built yet', () async {
      payday = 25;
      now = at(2026, 12, 24); // last day of the Nov 25 cycle
      await novDays(14);
      final r = await make().run();
      expect(r.cycleStart, '2026-10-25'); // the one before, not the running
      expect((await rows()).map((x) => x.periodStart), ['2026-10-25']);
    });

    test('a cycle skipped entirely is not caught up', () async {
      await novDays(14);
      now = at(2027, 1, 15); // the user opens in mid-January
      final r = await make().run();
      expect(r.cycleStart, '2026-12-01');
      expect(await rows(), isEmpty);
    });
  });

  group('idempotence and safety', () {
    test('a second run adds nothing and does no work', () async {
      await novDays(14);
      final b = make();
      await b.run();
      final second = await b.run();
      expect(second.cycleStart, isNull); // marker: nothing handled again
      expect(await rows(), hasLength(1));
    });

    test('two runs started together give one recap', () async {
      await novDays(14);
      final b = make();
      await Future.wait([b.run(), b.run()]);
      expect(await rows(), hasLength(1));
    });

    test('a lost marker rebuilds nothing and keeps seen_at', () async {
      await novDays(14);
      await make().run();
      await recaps.markSeen('2026-11-01', egp, at: 555);
      final before = (await rows()).single;
      await tx(at(2026, 11, 29), amount: 99999, direction: 'income');
      await settings.set(Settings.recapBuiltThrough, '');
      final r = await make().run();
      expect(r.built, isEmpty);
      final after = (await rows()).single;
      expect(after.payload, before.payload);
      expect(after.seenAt, 555);
    });

    test('a transaction added later does not rewrite a built recap', () async {
      await novDays(14);
      final b = make();
      await b.run();
      final before = (await rows()).single.payload;
      await tx(at(2026, 11, 29), amount: 99999);
      await b.run();
      expect((await rows()).single.payload, before);
    });

    test('gate off: no row, no marker', () async {
      await novDays(14);
      final r = await make(enabled: false).run();
      expect(r.cycleStart, isNull);
      expect(await rows(), isEmpty);
      expect(await settings.get(Settings.recapBuiltThrough), '');
    });

    test('the last 12 periods are kept per currency', () async {
      for (var m = 1; m <= 14; m++) {
        final key = '2025-${m.toString().padLeft(2, '0')}-01';
        await recaps.insertOnce(
          periodStart: m <= 12 ? key : '2026-0${m - 12}-01',
          currency: egp,
          payload: {'v': 1},
          at: 1,
        );
      }
      await recaps.insertOnce(
        periodStart: '2025-01-01',
        currency: usd,
        payload: {'v': 1},
        at: 1,
      );
      await novDays(14);
      await make().run();
      final egpRows = (await rows()).where((r) => r.currency == 'EGP').toList();
      expect(egpRows, hasLength(12));
      expect(egpRows.first.periodStart, '2026-11-01'); // newest kept
      expect(egpRows.any((r) => r.periodStart == '2025-01-01'), isFalse);
      expect((await rows()).where((r) => r.currency == 'USD'), hasLength(1));
    });
  });

  group('goal entries in the cycle', () {
    test(
      'deposits minus withdrawals dated in the cycle, per currency',
      () async {
        Future<void> goal(String id, String cur) => db
            .into(db.goals)
            .insert(
              GoalsCompanion.insert(
                id: id,
                name: id,
                icon: 'flag',
                unit: 'money',
                currency: Value(cur),
                targetMinor: const Value(1000000),
                status: 'active',
                createdAt: t0,
                updatedAt: t0,
              ),
            );
        Future<void> entry(String id, String g, String kind, int a, String d) =>
            db
                .into(db.goalEntries)
                .insert(
                  GoalEntriesCompanion.insert(
                    id: id,
                    goalId: g,
                    kind: kind,
                    amountMinor: a,
                    entryDate: d,
                    createdAt: t0,
                  ),
                );
        await goal('g1', 'EGP');
        await goal('g2', 'USD');
        await entry('e1', 'g1', 'manual', 5000, '2026-11-05');
        await entry('e2', 'g1', 'withdraw', 1500, '2026-11-20');
        await entry('e3', 'g1', 'manual', 9999, '2026-12-01'); // next cycle
        await entry('e4', 'g2', 'withdraw', 100, '2026-11-10'); // net negative
        final repo = GoalsRepository(
          db,
          nowMs: () => now,
          newId: () => 'n${seq++}',
          offsetMinAt: (_) => 120,
          recategorize: (_, _) async {},
        );
        final cycle = Cycle(
          start: CivilDate(2026, 11, 1),
          end: CivilDate(2026, 11, 30),
        );
        expect(await repo.entriesNetInCycle(cycle), {egp: Money(egp, 3500)});
      },
    );
  });

  group('notification', () {
    final running = Cycle(
      start: CivilDate(2026, 11, 1),
      end: CivilDate(2026, 11, 30),
    );

    test(
      'qualifying cycle: scheduled for 09:00 on the next first day',
      () async {
        final gw = _Gw();
        final ok = await scheduleRecapNotice(
          notifications: service(gw),
          running: running,
          qualifies: true,
          title: 'T',
          body: 'B',
        );
        expect(ok, isTrue);
        final n = gw.scheduled.single;
        expect(n.at, DateTime(2026, 12, 1, 9).toUtc());
        expect(n.type, NotificationType.monthlyRecap);
        expect(n.payload, '/recap/${running.key}');
        expect(
          n.id,
          NotificationService.idFor(
            type: NotificationType.monthlyRecap,
            subjectId: recapNoticeSubject,
            periodKey: '2026-11-01',
          ),
        );
      },
    );

    test(
      'not enough data: nothing scheduled, an earlier alarm cancelled',
      () async {
        final gw = _Gw();
        final ok = await scheduleRecapNotice(
          notifications: service(gw),
          running: running,
          qualifies: false,
          title: 'T',
          body: 'B',
        );
        expect(ok, isFalse);
        expect(gw.scheduled, isEmpty);
        expect(gw.cancelled, hasLength(1));
      },
    );

    test(
      'scheduling twice uses the same id (replaces, never doubles)',
      () async {
        final gw = _Gw();
        final s = service(gw);
        for (var i = 0; i < 2; i++) {
          await scheduleRecapNotice(
            notifications: s,
            running: running,
            qualifies: true,
            title: 'T',
            body: 'B',
          );
        }
        expect(gw.scheduled.map((n) => n.id).toSet(), hasLength(1));
      },
    );

    test('hide amounts: the text is the same and carries no amount', () async {
      final gw = _Gw();
      await scheduleRecapNotice(
        notifications: service(gw, hide: true),
        running: running,
        qualifies: true,
        title: 'Nov recap',
        body: 'Your Nov recap is ready',
      );
      expect(gw.scheduled.single.body, 'Your Nov recap is ready');
      expect(gw.scheduled.single.title, 'Nov recap');
    });

    test('the type switched off: nothing is scheduled', () async {
      final gw = _Gw();
      final ok = await scheduleRecapNotice(
        notifications: service(gw, on: false),
        running: running,
        qualifies: true,
        title: 'T',
        body: 'B',
      );
      expect(ok, isFalse);
      expect(gw.scheduled, isEmpty);
    });

    test(
      'runningQualifies: 14 days in the running cycle, any currency',
      () async {
        now = at(2026, 11, 20);
        final b = make();
        await novDays(13, currency: 'USD');
        expect(await b.runningQualifies(), isFalse);
        await tx(at(2026, 11, 14), currency: 'USD');
        expect(await b.runningQualifies(), isTrue);
        expect(await make(enabled: false).runningQualifies(), isFalse);
      },
    );
  });
}
