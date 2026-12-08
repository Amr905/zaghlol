// T-399 (FR-GOAL-09, FR-BAK-06): backup and restore carry the PLAN-AHEAD
// data (goals, goal entries, fee notes, fee types, streak days, recaps and
// their settings). Real encrypted databases, synthetic rows only.
//
// Negative proofs (3, run red locally by breaking the guard, see the task
// report): a goal entry pointing at a missing transaction (or goal) is
// refused, never dropped or restored; a newer-schema snapshot is refused
// (EC-26); the round trip notices a plan-ahead table that stops travelling.

import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show GeneratedDatabase, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/encrypted_open.dart';
import 'package:zaghlol/features/backup/application/backup_snapshot_exception.dart';
import 'package:zaghlol/features/backup/application/snapshot_tables.dart';
import 'package:zaghlol/features/backup/crypto/backup_format.dart';
import 'package:zaghlol/features/backup/crypto/backup_keys.dart';

import '../../../core/db/db_open_harness.dart';
import '../../../core/db/financial_fixtures.dart' show t0;
import '../../../core/db/schema_v8_database.dart';
import '../../../core/db/v10_columns.dart';
import '../../../core/db/v9_columns.dart';
import 'snapshot_test_support.dart';

Matcher _snapCode(BackupSnapshotErrorCode c) => throwsA(
  isA<BackupSnapshotException>().having((e) => e.reason, 'reason', c),
);

Stream<List<int>> _stream(Uint8List b) async* {
  for (var i = 0; i < b.length; i += 50000) {
    yield b.sublist(i, i + 50000 > b.length ? b.length : i + 50000);
  }
}

const List<String> planAheadTables = [
  'goals',
  'goal_entries',
  'fee_notes',
  'streak_days',
  'recaps',
];

/// Plan-ahead settings, including keys no list in the backup code names
/// (T-394's `recap.built_through`, `notif.monthly_recap`): settings travel
/// whole, with no per-key list.
const Map<String, String> planAheadSettings = {
  'streak.show': '0',
  'streak.best': '12',
  'forecast.warn_below.egp': '150000',
  'notif.goals': '1',
  'notif.tight_day': '0',
  'notif.monthly_recap': '1',
  'recap.built_through': '2026-10-01',
};

/// Goal entries whose transaction is missing (must be 0 after any restore).
Future<int> danglingGoalEntries(GeneratedDatabase db) async =>
    (await db
            .customSelect(
              'SELECT count(*) AS n FROM goal_entries e '
              'LEFT JOIN transactions t ON t.id = e.txn_id '
              'LEFT JOIN goals g ON g.id = e.goal_id '
              'WHERE (e.txn_id IS NOT NULL AND t.id IS NULL) OR g.id IS NULL',
            )
            .getSingle())
        .read<int>('n');

/// More plan-ahead rows on top of [populateSource]: an archived gold goal
/// with milligram entries (manual, withdraw), a reached goal, a txn entry
/// whose transaction is soft-deleted (valid data, not counted), a typed fee
/// row, the settings.
Future<void> populatePlanAhead(AppDatabase db) async {
  for (final s in [
    'INSERT INTO goals (id, name, icon, unit, karat, target_minor, '
        'planned_minor, reserve, status, sort_order, created_at, updated_at) '
        "VALUES ('g3', 'دهب الشبكة', 'ring', 'gold', 24, 50000, 1250, 0, "
        "'archived', 4, $t0, $t0)",
    'INSERT INTO goals (id, name, icon, unit, currency, target_minor, '
        'target_date, status, reached_at, created_at, updated_at) VALUES '
        "('g4', 'Laptop', 'laptop', 'money', 'KWD', 350125, '2026-12-31', "
        "'reached', $t0, $t0, $t0)",
    'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, entry_date, '
        "note, created_at) VALUES ('ge2', 'g3', 'manual', 3250, '2026-10-02', "
        "'من الشغل', $t0)",
    'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, entry_date, '
        "created_at) VALUES ('ge3', 'g3', 'withdraw', 1000, '2026-10-05', $t0)",
    'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, entry_date, '
        "created_at) VALUES ('ge4', 'g4', 'manual', 350125, '2026-10-06', $t0)",
    "UPDATE transactions SET deleted_at = $t0 WHERE id = 'i1'",
    'INSERT INTO goal_entries (id, goal_id, kind, amount_minor, txn_id, '
        "entry_date, created_at) VALUES ('ge5', 'g1', 'txn', 100, 'i1', "
        "'2026-11-02', $t0)",
    'INSERT INTO transactions (id, account_id, source, direction, '
        'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
        'category_source, fee_type, created_at, updated_at) VALUES '
        "('fee1', 'acc1', 'sms', 'fee', 250, 'EGP', $t0, 120, 'none', 'atm', "
        '$t0, $t0)',
    'INSERT INTO streak_days (day, currency, limit_minor, spend_minor, kept, '
        "closed_at) VALUES ('2026-11-02', 'EGP', 50000, 61000, 0, $t0)",
    'INSERT INTO recaps (period_start, currency, payload, created_at, '
        "seen_at) VALUES ('2026-09-01', 'USD', '{\"top\":[\"c1\"]}', $t0, $t0)",
    for (final e in planAheadSettings.entries)
      'INSERT OR REPLACE INTO settings (key, value, updated_at) VALUES '
          "('${e.key}', '${e.value}', $t0)",
  ]) {
    await db.customStatement(s);
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late Phone a;
  late Phone b;
  late BackupKeys keysA;

  setUp(() async {
    a = await Phone.create(seedA, 't399a');
    b = await Phone.create(seedB, 't399b');
    await populateSource(a.db);
    await populatePlanAhead(a.db);
    await populateTarget(b.db);
    keysA = await a.cipher.createKey(passphrase);
  });

  tearDown(() async {
    keysA.zeroize();
    await a.dispose();
    await b.dispose();
  });

  Future<Uint8List> backupOfA() => collectBytes(
    a.service().write(
      keysA,
      seq: 1,
      platform: BackupPlatform.android,
      appVersion: '1.0.0+1',
      chunkSize: minChunkSize,
    ),
  );

  test('the plan-ahead tables are backed up (not device tables)', () {
    for (final t in planAheadTables) {
      expect(backedUpTables, contains(t));
      expect(deviceTables, isNot(contains(t)));
    }
  });

  test('AC1 round trip: backup with goals → wipe → restore → identical '
      'rows, settings (any key) and fee types', () async {
    final before = await dump(a.db, backedUpTables);
    for (final t in planAheadTables) {
      expect(before[t], isNotEmpty, reason: t);
    }
    expect(before['goal_entries'], hasLength(5));
    final file = await backupOfA();

    // Wipe the plan-ahead data, the settings and the fee types.
    for (final s in [
      'DELETE FROM goal_entries',
      'DELETE FROM goals',
      'DELETE FROM fee_notes',
      'DELETE FROM streak_days',
      'DELETE FROM recaps',
      'DELETE FROM settings',
      'UPDATE transactions SET fee_type = NULL',
    ]) {
      await a.db.customStatement(s);
    }
    expect(await dump(a.db, backedUpTables), isNot(before));

    final outcome = await a.service().restore(_stream(file), passphrase);
    expect(outcome.schemaVersion, appSchemaVersion);
    expect(await dump(a.db, backedUpTables), before);
    expect(await danglingGoalEntries(a.db), 0);

    // Gold goals keep their unit and milligrams; money goals their currency.
    final units = await a.db
        .customSelect(
          'SELECT id, unit, currency, karat, target_minor FROM goals '
          'ORDER BY id',
        )
        .get();
    expect(
      [for (final r in units) r.data],
      [
        {
          'id': 'g1',
          'unit': 'money',
          'currency': 'EGP',
          'karat': null,
          'target_minor': 2000000,
        },
        {
          'id': 'g2',
          'unit': 'gold',
          'currency': null,
          'karat': 21,
          'target_minor': 10000,
        },
        {
          'id': 'g3',
          'unit': 'gold',
          'currency': null,
          'karat': 24,
          'target_minor': 50000,
        },
        {
          'id': 'g4',
          'unit': 'money',
          'currency': 'KWD',
          'karat': null,
          'target_minor': 350125,
        },
      ],
    );
    final settings = {
      for (final r
          in await a.db.customSelect('SELECT key, value FROM settings').get())
        r.read<String>('key'): r.read<String>('value'),
    };
    expect(settings, containsPair('recap.built_through', '2026-10-01'));
    for (final e in planAheadSettings.entries) {
      expect(settings[e.key], e.value, reason: e.key);
    }
  });

  test('AC1 on another phone: the plan-ahead rows arrive identical; the '
      'soft-deleted transaction keeps its entry', () async {
    final before = await dump(a.db, planAheadTables);
    await b.service().restore(_stream(await backupOfA()), passphrase);
    expect(await dump(b.db, planAheadTables), before);
    expect(await danglingGoalEntries(b.db), 0);
    final ge5 = await b.db
        .customSelect(
          'SELECT t.deleted_at AS d FROM goal_entries e JOIN transactions t '
          "ON t.id = e.txn_id WHERE e.id = 'ge5'",
        )
        .getSingle();
    expect(ge5.read<int?>('d'), isNotNull);
  });

  test('AC2: a backup made before v9 (schema v8) restores with no goals and '
      'no error; every older table equal row for row', () async {
    Future<void> makeV8(File f) => makeV8File(f, seed: 97);
    final file = await craftBackup(
      a,
      keysA,
      headerSchema: 8,
      prepareSnapshot: (snap, kSnap) async {
        final v8 = File('${snap.parent.path}/v8.db');
        await makeV8(v8);
        final src = openRaw(v8, keyOf(97));
        final dst = openRaw(snap, kSnap);
        dst.execute('PRAGMA journal_mode = DELETE');
        await src.backup(dst, nPage: -1).drain<void>();
        src.close();
        for (final t in deviceTables.reversed) {
          dst.execute('DELETE FROM "$t"');
        }
        dst.close();
      },
    );
    final older = [
      for (final t in backedUpTables)
        if (!planAheadTables.contains(t)) t,
    ];
    final dir = await Directory.systemTemp.createTemp('zaghlol_t399_v8_');
    addTearDown(() => dir.delete(recursive: true));
    await makeV8(File('${dir.path}/x.db'));
    final raw = V8Database(
      openEncryptedExecutor(
        File('${dir.path}/x.db'),
        keyOf(97),
        inBackground: false,
      ),
    );
    final Map<String, List<String>> v8Rows;
    try {
      v8Rows = await dump(raw, older);
    } finally {
      await raw.close();
    }
    expect(v8Rows['transactions'], hasLength(greaterThan(10)));

    final outcome = await b.service().restore(_stream(file), passphrase);
    expect(outcome.schemaVersion, 8);
    expect(await userVersionOf(b.db), appSchemaVersion);
    expect(
      await dump(
        b.db,
        older,
        without: {
          'transactions': {...v9TransactionColumns, ...v10TransactionColumns},
        },
      ),
      v8Rows,
    );
    for (final t in planAheadTables) {
      expect((await dump(b.db, [t]))[t], isEmpty, reason: t);
    }
    // The v8 → v9 backfill typed the older fee rows.
    final untyped = await b.db
        .customSelect(
          "SELECT count(*) AS n FROM transactions WHERE direction = 'fee' "
          'AND fee_type IS NULL',
        )
        .getSingle();
    expect(untyped.read<int>('n'), 0);
  });

  group('refusals leave the live database untouched', () {
    late Map<String, List<String>> before;
    setUp(() async => before = await fullDump(b.db));

    Future<void> expectRefused(
      Uint8List file,
      BackupSnapshotErrorCode c,
    ) async {
      await expectLater(
        b.service().restore(_stream(file), passphrase),
        _snapCode(c),
      );
      expect(await fullDump(b.db), before);
      expect(b.workDir.existsSync(), isFalse);
    }

    test('NP1: a goal entry pointing at a missing transaction is refused, '
        'never dropped or restored', () async {
      final file = await craftBackup(
        a,
        keysA,
        mutate: (db) => db.execute(
          "UPDATE goal_entries SET txn_id = 'gone' WHERE id = 'ge1'",
        ),
      );
      await expectRefused(file, BackupSnapshotErrorCode.corruptContents);
    });

    test('NP1: a goal entry of a missing goal is refused', () async {
      final file = await craftBackup(
        a,
        keysA,
        mutate: (db) => db.execute(
          "UPDATE goal_entries SET goal_id = 'gone' WHERE id = 'ge2'",
        ),
      );
      await expectRefused(file, BackupSnapshotErrorCode.corruptContents);
    });

    test(
      'NP2 (EC-26): a newer-schema snapshot with goals is still refused',
      () async {
        final file = await craftBackup(
          a,
          keysA,
          mutate: (db) =>
              db.execute('PRAGMA user_version = ${appSchemaVersion + 1}'),
        );
        await expectRefused(file, BackupSnapshotErrorCode.newerSchema);
      },
    );
  });
}
