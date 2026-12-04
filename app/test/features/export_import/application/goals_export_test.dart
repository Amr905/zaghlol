// T-399 (FR-GOAL-09): the Goals and Goal entries export sheets. Synthetic
// data only.

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/features/export_import/application/export.dart';
import 'package:zaghlol/features/export_import/data/goals_export_source.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/goals/data/goals_repository.dart';
import 'package:zaghlol/features/transactions/application/bulk_edit.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol/features/transactions/domain/transaction_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/financial_fixtures.dart';

class _Repo implements TransactionRepository {
  _Repo(this.rows);
  final List<TransactionRecord> rows;
  @override
  Future<List<TransactionRecord>> query({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
    PageRequest page = const PageRequest(),
  }) async => page.after == null ? rows.take(page.limit).toList() : const [];

  @override
  Future<int> count({
    TransactionFilter filter = const TransactionFilter(),
    String? text,
  }) async => rows.length;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Records every file; [backOutAt] makes the save dialog of that write (0
/// based) report "backed out".
class _Dest implements ConfirmingExportDestination {
  _Dest({this.backOutAt});
  final int? backOutAt;
  final List<(String, Uint8List)> files = [];
  @override
  bool lastSaved = false;
  @override
  Future<void> write(String n, Uint8List b) async {
    lastSaved = files.length != backOutAt;
    files.add((n, b));
  }
}

TransactionRecord _t(int i) => TransactionRecord(
  id: 't$i',
  accountId: 'a1',
  source: TxnSource.manual,
  direction: TxnDirection.expense,
  status: TxnStatus.posted,
  amount: Money(Currency.of('EGP'), 12345),
  occurredAt: DateTime.utc(2026, 1, 31),
  occurredTzOffsetMin: 120,
  categorySource: CategorySource.none,
  isUserVerified: true,
  isInternal: false,
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
);

EntitlementState _gold() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  c
      .read(entitlementStateProvider.notifier)
      .applyVerified(verified: true, status: 'active');
  return c.read(entitlementStateProvider);
}

const GoalExportRow kwdGoal = GoalExportRow(
  id: 'g1',
  name: '=Trip سفر',
  icon: 'plane',
  gold: false,
  currency: 'KWD',
  karat: null,
  targetMinor: 2000500,
  plannedMinor: 1250,
  savedMinor: 7,
  targetDate: '2027-06-30',
  reserve: true,
  linkedAccountId: null,
  status: 'active',
  sortOrder: 0,
  reachedAtMs: null,
  createdAtMs: 0,
);

const GoalExportRow goldGoal = GoalExportRow(
  id: 'g2',
  name: 'دهب',
  icon: 'gold',
  gold: true,
  currency: null,
  karat: 21,
  targetMinor: 12345,
  plannedMinor: 0,
  savedMinor: null,
  targetDate: null,
  reserve: false,
  linkedAccountId: 'acc1',
  status: 'reached',
  sortOrder: 3,
  reachedAtMs: 1000,
  createdAtMs: 0,
);

const GoalsExport sample = GoalsExport(
  [kwdGoal, goldGoal],
  [
    GoalEntryExportRow(
      id: 'e1',
      goalId: 'g1',
      date: '2026-11-01',
      kind: 'manual',
      minor: 5,
      txnId: null,
      note: '+note',
    ),
    GoalEntryExportRow(
      id: 'e2',
      goalId: 'g2',
      date: '2026-11-02',
      kind: 'withdraw',
      minor: 1500,
      txnId: null,
      note: null,
    ),
    GoalEntryExportRow(
      id: 'orphan',
      goalId: 'gone',
      date: '2026-11-02',
      kind: 'manual',
      minor: 1,
      txnId: null,
      note: null,
    ),
  ],
);

String _csv(Uint8List b) => utf8.decode(b.sublist(3));

Future<ExportOutcome> _run(
  ExportService svc,
  ExportDestination d, {
  ExportFormat format = ExportFormat.csv,
  EntitlementState? entitlement,
}) => svc.export(
  entitlement: entitlement ?? _gold(),
  filter: const TransactionFilter(),
  format: format,
  destination: d,
  warningAcknowledged: true,
  now: DateTime.utc(2026, 12, 4),
);

void main() {
  group('rows', () {
    test('gold grams from integer milligrams, three decimals', () {
      expect(goldGramsText(0), '0.000');
      expect(goldGramsText(5), '0.005');
      expect(goldGramsText(1000), '1.000');
      expect(goldGramsText(12345), '12.345');
      expect(goldGramsText(-1500), '-1.500');
    });

    test('a money goal: exact amounts in its own currency exponent (KWD), '
        'name neutralised, ISO dates', () {
      final r = goalExportRow(kwdGoal);
      expect(r, hasLength(goalsExportHeader.length));
      expect(r[1], "'=Trip سفر");
      expect(r.sublist(3, 9), [
        'money',
        'KWD',
        '',
        '2000.500',
        '1.250',
        '0.007',
      ]);
      expect(r[9], '2027-06-30');
      expect(r[10], '1');
      expect(r[14], '');
      expect(r[15], '1970-01-01T00:00:00.000Z');
    });

    test('a gold goal keeps its unit: grams, karat, no currency; saved that '
        'does not count is empty', () {
      final r = goalExportRow(goldGoal);
      expect(r.sublist(3, 9), ['gold', '', '21', '12.345', '0.000', '']);
      expect(r[12], 'reached');
      expect(r[14], '1970-01-01T00:00:01.000Z');
    });

    test('entries carry the goal unit; an entry of an unknown goal is left '
        'out; notes neutralised', () {
      final (goals, entries) = goalsExportTables(sample);
      expect(goals.first, goalsExportHeader);
      expect(goals, hasLength(3));
      expect(entries.first, goalEntriesExportHeader);
      expect(entries.sublist(1), [
        [
          'e1',
          'g1',
          '2026-11-01',
          'manual',
          '0.005',
          'money',
          'KWD',
          '',
          "'+note",
        ],
        ['e2', 'g2', '2026-11-02', 'withdraw', '1.500', 'gold', '', '', ''],
      ]);
    });

    test('an unknown currency code fails the export (no wrong figure)', () {
      const bad = GoalExportRow(
        id: 'g',
        name: 'x',
        icon: 'x',
        gold: false,
        currency: 'ZZZ',
        karat: null,
        targetMinor: null,
        plannedMinor: 1,
        savedMinor: 0,
        targetDate: null,
        reserve: true,
        linkedAccountId: null,
        status: 'active',
        sortOrder: 0,
        reachedAtMs: null,
        createdAtMs: 0,
      );
      expect(() => goalExportRow(bad), throwsA(isA<CorruptMoney>()));
    });
  });

  group('service', () {
    test(
      'CSV, Gold: the transactions file, then goals and goal entries',
      () async {
        final d = _Dest();
        final out = await _run(
          ExportService(_Repo([_t(1)]), goals: () async => sample),
          d,
        );
        expect(out, isA<ExportWritten>());
        expect((out as ExportWritten).fileName, 'zaghlol-export-20261204.csv');
        expect(out.extraFiles, [
          'zaghlol-goals-20261204.csv',
          'zaghlol-goal-entries-20261204.csv',
        ]);
        expect(
          [for (final f in d.files) f.$1],
          [out.fileName, ...out.extraFiles],
        );
        // The transactions file is unchanged (importable).
        expect(_csv(d.files[0].$2).split('\r\n').first, exportHeader.join(','));
        expect(
          _csv(d.files[1].$2).split('\r\n').first,
          goalsExportHeader.join(','),
        );
        expect(
          _csv(d.files[2].$2),
          contains('e2,g2,2026-11-02,withdraw,1.500'),
        );
      },
    );

    test('CSV: no goal → one file; no source → one file', () async {
      for (final svc in [
        ExportService(
          _Repo([_t(1)]),
          goals: () async => const GoalsExport([], []),
        ),
        ExportService(_Repo([_t(1)])),
      ]) {
        final d = _Dest();
        final out = await _run(svc, d) as ExportWritten;
        expect(out.extraFiles, isEmpty);
        expect(d.files, hasLength(1));
      }
    });

    test('CSV: a backed-out save dialog offers no further file', () async {
      final d = _Dest(backOutAt: 0);
      final out = await _run(
        ExportService(_Repo([_t(1)]), goals: () async => sample),
        d,
      ) as ExportWritten;
      expect(d.files, hasLength(1));
      expect(out.extraFiles, isEmpty);
      final d2 = _Dest(backOutAt: 1);
      await _run(ExportService(_Repo([_t(1)]), goals: () async => sample), d2);
      expect(d2.files, hasLength(2));
    });

    test('XLSX: one workbook, three named sheets; without goals the bytes '
        'are the old one-sheet file', () async {
      final d = _Dest();
      await _run(
        ExportService(_Repo([_t(1)]), goals: () async => sample),
        d,
        format: ExportFormat.xlsx,
      );
      expect(d.files, hasLength(1));
      final s = utf8.decode(d.files.single.$2, allowMalformed: true);
      expect(
        s,
        contains('<sheet name="Transactions" sheetId="1" r:id="rId1"/>'),
      );
      expect(s, contains('<sheet name="Goals" sheetId="2" r:id="rId2"/>'));
      expect(
        s,
        contains('<sheet name="Goal entries" sheetId="3" r:id="rId3"/>'),
      );
      expect(s, contains('xl/worksheets/sheet3.xml'));
      // Gold grams and KWD amounts are numbers, exact.
      expect(s, contains('<c r="G3"><v>12.345</v></c>'));
      expect(s, contains('<c r="E2"><v>0.005</v></c>'));

      final plain = _Dest();
      await _run(
        ExportService(_Repo([_t(1)])),
        plain,
        format: ExportFormat.xlsx,
      );
      final table = [exportHeader, exportRow(_t(1))];
      expect(plain.files.single.$2, encodeXlsx(table));
    });

    test('Free: preview only; goals are never read', () async {
      var reads = 0;
      final d = _Dest();
      final out = await _run(
        ExportService(
          _Repo([_t(1)]),
          goals: () async {
            reads++;
            return sample;
          },
        ),
        d,
        entitlement: EntitlementState.free,
      );
      expect(out, isA<ExportPreview>());
      expect(reads, 0);
      expect(d.files, isEmpty);
    });
  });

  group('loadGoalsExport (in-memory DB)', () {
    late EncryptedDb edb;
    late AppDatabase db;
    late GoalsRepository repo;
    var seq = 1;

    setUp(() async {
      edb = await EncryptedDb.open(background: false);
      db = edb.db;
      seq = 1;
      await db.into(db.accounts).insert(account('acc1'));
      await CategoriesDao(db).upsertSystem(
        code: 'savings',
        nameAr: 'ادخار',
        nameEn: 'Savings',
        icon: 'savings',
        color: '#60B669',
        bucket: 'savings',
        sort: 13,
      );
      final now = DateTime.utc(2026, 11, 10, 10);
      repo = GoalsRepository(
        db,
        nowMs: () => now.millisecondsSinceEpoch,
        newId: () => 'g${seq++}',
        offsetMinAt: (_) => 120,
        recategorize: (txnId, categoryId) => BulkEditUseCase(
          db,
          clock: () => now,
          newId: () => 'u${seq++}',
        ).apply({txnId}, SetCategory(categoryId)),
      );
    });
    tearDown(() => edb.close());

    test('every status, the live txn amount, a soft-deleted txn entry left '
        'out, gold in grams', () async {
      final egp = Currency.of('EGP');
      final m = await repo.createMoneyGoal(
        name: 'Trip',
        icon: 'trip',
        target: Money(egp, 500000),
        planned: Money(egp, 20000),
      );
      final g = await repo.createGoldGoal(
        name: 'Gold',
        icon: 'gold',
        karat: 21,
        targetMilligrams: 10000,
      );
      await repo.addGoldManual(g, 2500);
      await repo.archive(g);
      await repo.addManual(m, Money(egp, 1000), date: CivilDate(2026, 11, 1));
      for (final id in ['tx1', 'tx2']) {
        await db
            .into(db.transactions)
            .insert(
              txn(
                id,
                amountMinor: 7000,
                occurredAt: DateTime.utc(
                  2026,
                  11,
                  3,
                  10,
                ).millisecondsSinceEpoch,
              ).copyWith(occurredTzOffsetMin: const Value(120)),
            );
        await repo.assignTransaction(m, id);
      }
      // The live transaction's amount wins over the stored entry amount.
      await db.customStatement(
        "UPDATE transactions SET amount_minor = 7100 WHERE id = 'tx1'",
      );
      await db.customStatement(
        "UPDATE transactions SET deleted_at = 1 WHERE id = 'tx2'",
      );

      final x = await loadGoalsExport(repo);
      expect(
        [for (final r in x.goals) (r.id, r.status, r.gold)],
        [(m, 'active', false), (g, 'archived', true)],
      );
      expect(
        [for (final e in x.entries) (e.goalId, e.kind, e.minor)],
        [(m, 'manual', 1000), (m, 'txn', 7100), (g, 'manual', 2500)],
      );
      final (goals, entries) = goalsExportTables(x);
      expect(goals[1][8], '81.00'); // saved: 10.00 + 71.00
      expect(goals[2].sublist(3, 9), [
        'gold',
        '',
        '21',
        '10.000',
        '0.000',
        '2.500',
      ]);
      expect(entries[2][2], '2026-11-03');
    });
  });
}
