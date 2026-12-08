// T-309 (D-97): the real v7 → v8 step on an encrypted file through the app's
// opener: the pre-migration copy is made and deleted; every v7 row survives
// byte for byte (rowid, type, value) with the three new columns at their
// defaults; the migrated schema equals a fresh v8 and the committed v8 dump;
// FK and integrity checks are clean; the new CHECKs hold. A failing step is
// rolled back byte for byte. Also: the frozen step equals the dumps. Keys
// and data synthetic.

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/app_database_opener.dart';
import 'package:zaghlol/core/db/encrypted_open.dart';
import 'package:zaghlol/core/db/migrations/v8_fx_estimate.dart';
import 'package:zaghlol/core/db/schema_shape.dart';

import '../../support/fake_secret_store.dart';
import '../../support/file_snapshot.dart';
import 'db_open_harness.dart';
import 'financial_fixtures.dart' show failureOf;
import 'migration_harness_test.dart' show settle;
import 'migration_v2_test.dart' show dumpShape, freshShape;
import 'migration_v3_test.dart' show dumpEntries;
import 'migration_v7_test.dart' show columnsOf, exactRows, v6SampleTables;
import 'schema_v7_database.dart';
import 'v8_columns.dart';
import 'v10_columns.dart';
import 'v9_columns.dart';

/// Every table of a v7 file the samples fill.
final List<String> v7SampleTables = v6SampleTables;

Future<void> prepareV7(DbWorld world, {List<String> extra = const []}) async {
  final first = openedDb(await world.open(executor: foregroundExecutor));
  await first.close();
  for (final f in world.dbDir.listSync()) {
    f.deleteSync();
  }
  await makeV7File(world.mainFile, extra: extra);
}

typedef V7Snapshot = ({
  Map<String, List<String>> columns,
  Map<String, List<String>> rows,
});

Future<V7Snapshot> snapshotV7(DbWorld world) async {
  final raw = V7Database(
    openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
  );
  try {
    final columns = <String, List<String>>{};
    final rows = <String, List<String>>{};
    for (final t in v7SampleTables) {
      columns[t] = await columnsOf(raw, t);
      rows[t] = await exactRows(raw, t, columns[t]!);
    }
    return (columns: columns, rows: rows);
  } finally {
    await raw.close();
  }
}

void main() {
  late DbWorld world;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    world = await DbWorld.create(FakeSecretStore(), tag: 't309_mig');
  });

  tearDown(() => world.dispose());

  test('the frozen v7 → v8 step: the one changed object is transactions, '
      'whose v8 SQL is the v7 columns plus exactly the three added ones, '
      'before the table CHECK', () {
    final v7 = {for (final (n, s) in dumpEntries(7)) n: s};
    final v8 = dumpEntries(8);
    final v8ByName = {for (final (n, s) in v8) n: s};
    expect(v8ByName.keys.toSet(), v7.keys.toSet());
    expect(
      [
        for (final (name, sql) in v8)
          if (v7[name] != sql) name,
      ],
      ['transactions'],
    );

    const prefix = 'ALTER TABLE "transactions" ADD COLUMN ';
    final added = [
      for (final s in v8AddTransactionColumns) s.substring(prefix.length),
    ];
    for (final s in v8AddTransactionColumns) {
      expect(s, startsWith(prefix));
    }
    expect(
      [for (final c in added) c.split(' ').first],
      [for (final c in v8TransactionColumns) '"$c"'],
    );
    const tableCheck =
        ', CHECK((original_amount_minor IS NULL)=(original_currency IS NULL)));';
    final before = v7['transactions']!;
    expect(before, endsWith(tableCheck));
    final head = before.substring(0, before.length - tableCheck.length);
    expect(v8ByName['transactions'], '$head, ${added.join(', ')}$tableCheck');
  });

  test('the v7 helper equals the committed v7 dump', () async {
    final db = V7Database(NativeDatabase.memory(), populated: false);
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    expect(
      sameSchemaShape(await schemaShapeOf(db), await dumpShape(7)),
      isTrue,
    );
  });

  for (final background in [true, false]) {
    final mode = background ? 'background' : 'foreground';

    test('v7 → v8 through the opener: copy made then deleted, every v7 row '
        'byte-identical, new columns 0 / NULL / NULL, schema = fresh v8 = '
        'dump, FK and integrity checks clean, the new CHECKs hold '
        '($mode)', () async {
      await prepareV7(world);
      final before = await snapshotV7(world);
      expect(before.rows['transactions'], hasLength(greaterThan(10)));

      final result = await world.open(
        executor: background ? defaultDbExecutor : foregroundExecutor,
      );
      final opened = result as DbOpened<AppDatabase>;
      final db = opened.db;
      addTearDown(db.close);
      expect(opened.migratedFrom, 7);
      expect(db.attemptedUpgradeFrom, 7);
      expect(await userVersionOf(db), appSchemaVersion);
      expect(world.files.migrateTmp.existsSync(), isFalse);
      expect(world.files.migratePart.existsSync(), isFalse);

      for (final t in v7SampleTables) {
        expect(await columnsOf(db, t), [
          ...before.columns[t]!,
          if (t == 'transactions') ...[
            ...v8TransactionColumns,
            ...v9TransactionColumns,
            ...v10TransactionColumns,
          ],
        ], reason: t);
        expect(
          await exactRows(db, t, before.columns[t]!),
          before.rows[t],
          reason: t,
        );
      }
      final fx = await db
          .customSelect(
            'SELECT amount_estimated AS e, fx_rate_e9 AS r, '
            'fx_rate_source AS s, count(*) AS n FROM transactions GROUP BY 1, 2, 3',
          )
          .get();
      expect(
        [for (final r in fx) r.data],
        [
          {
            'e': 0,
            'r': null,
            's': null,
            'n': before.rows['transactions']!.length,
          },
        ],
      );

      final live = await schemaShapeOf(db);
      expect(sameSchemaShape(live, await freshShape()), isTrue);
      expect(sameSchemaShape(live, await dumpShape(appSchemaVersion)), isTrue);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      expect(
        (await db.customSelect('PRAGMA integrity_check').getSingle())
            .data
            .values
            .single,
        'ok',
      );

      // An estimate needs its original and its rate.
      expect(
        await failureOf(
          db,
          "UPDATE transactions SET amount_estimated = 1 WHERE id = 'fxb7'",
        ),
        DbWriteException.constraintCheck,
      );
      expect(
        await failureOf(
          db,
          "UPDATE transactions SET amount_estimated = 1 WHERE id = 'fxa7'",
        ),
        DbWriteException.constraintCheck,
      );
      expect(
        await failureOf(
          db,
          'UPDATE transactions SET fx_rate_e9 = 50000000000, '
          "fx_rate_source = 'daily', amount_estimated = 1 WHERE id = 'fxa7'",
        ),
        isNull,
      );
      for (final bad in [
        "fx_rate_source = 'guess'",
        'fx_rate_e9 = 0',
        'fx_rate_e9 = 1.5',
        'amount_estimated = 2',
      ]) {
        expect(
          await failureOf(db, "UPDATE transactions SET $bad WHERE id = 'fxa7'"),
          DbWriteException.constraintCheck,
          reason: bad,
        );
      }
    });
  }

  test('reopening a migrated v7 file is a plain open', () async {
    await prepareV7(world);
    await openedDb(await world.open(executor: foregroundExecutor)).close();
    final again = openedDb(await world.open(executor: foregroundExecutor));
    addTearDown(again.close);
    expect(again.attemptedUpgradeFrom, isNull);
  });

  for (final (what, extra) in [
    (
      'a stray transactions column with a new name',
      ['ALTER TABLE transactions ADD COLUMN fx_rate_source TEXT'],
    ),
    (
      'a stray transactions column named like the last added one',
      ['ALTER TABLE transactions ADD COLUMN amount_estimated INTEGER'],
    ),
  ]) {
    test('a failing v7 → v8 step ($what) is DB_MIGRATION_FAILED(restored): '
        'every file byte-identical, still v7, rows intact', () async {
      await prepareV7(world, extra: extra);
      final rowsBefore = await snapshotV7(world);
      final before = snapshotFiles(world.dbDir);
      final result = await world.open();
      final failed = result as DbOpenFailed;
      expect(failed.code, DbOpenFailureCode.migrationFailed);
      expect(failed.restored, isTrue);
      expect(failed.fromVersion, 7);
      expect(failed.toVersion, appSchemaVersion);
      await settle(world);
      expect(sameSnapshot(before, snapshotFiles(world.dbDir)), isTrue);
      expect(world.wipeLog, isEmpty);
      expect((await snapshotV7(world)).rows, rowsBefore.rows);
      final raw = V7Database(
        openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
      );
      addTearDown(raw.close);
      expect(await userVersionOf(raw), 7);
    });
  }
}
