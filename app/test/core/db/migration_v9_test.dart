// T-381 (PLAN-AHEAD): the real v8 → v9 step on an encrypted file through the
// app's opener: the pre-migration copy is made and deleted; every v8 row
// survives byte for byte (rowid, type, value) in every v8 column; `fee_type`
// is `fx` on the T-309 FX fee rows, `other` on the other fee rows and NULL on
// every other row; the five new tables exist and are empty; the migrated
// schema equals a fresh v9 and the committed v9 dump; FK and integrity
// checks are clean. v1 → v9 also lands on the dump. A failing step
// (statement or backfill) is rolled back byte for byte. Also: the frozen
// step equals the dumps. Keys and data synthetic.

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/app_database_opener.dart';
import 'package:zaghlol/core/db/encrypted_open.dart';
import 'package:zaghlol/core/db/migrations/v9_plan_ahead.dart';
import 'package:zaghlol/core/db/schema_shape.dart';

import '../../support/fake_secret_store.dart';
import '../../support/file_snapshot.dart';
import 'db_open_harness.dart';
import 'migration_harness_test.dart' show settle;
import 'migration_v2_test.dart' show dumpShape, freshShape, prepareV1;
import 'migration_v3_test.dart' show dumpEntries;
import 'migration_v7_test.dart' show columnsOf, exactRows, v6SampleTables;
import 'schema_v8_database.dart';
import 'v10_columns.dart';
import 'v9_columns.dart';

/// Every table of a v8 file the samples fill.
final List<String> v8SampleTables = v6SampleTables;

/// The tables v9 creates.
const List<String> v9NewTables = [
  'goals',
  'goal_entries',
  'fee_notes',
  'streak_days',
  'recaps',
];

Future<void> prepareV8(DbWorld world, {List<String> extra = const []}) async {
  final first = openedDb(await world.open(executor: foregroundExecutor));
  await first.close();
  for (final f in world.dbDir.listSync()) {
    f.deleteSync();
  }
  await makeV8File(world.mainFile, extra: extra);
}

typedef V8Snapshot = ({
  Map<String, List<String>> columns,
  Map<String, List<String>> rows,
});

Future<V8Snapshot> snapshotV8(DbWorld world) async {
  final raw = V8Database(
    openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
  );
  try {
    final columns = <String, List<String>>{};
    final rows = <String, List<String>>{};
    for (final t in v8SampleTables) {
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
    world = await DbWorld.create(FakeSecretStore(), tag: 't381_mig');
  });

  tearDown(() => world.dispose());

  test('the frozen v8 → v9 step: the one changed object is transactions, '
      'whose v9 SQL is the v8 SQL plus exactly fee_type before the table '
      'CHECK; the added objects are the v9-only dump entries, in order, '
      'without IF NOT EXISTS', () {
    final v8 = {for (final (n, s) in dumpEntries(8)) n: s};
    final v9 = dumpEntries(9);
    final v9ByName = {for (final (n, s) in v9) n: s};
    expect(v9ByName.keys.toSet().containsAll(v8.keys), isTrue);
    expect(
      [
        for (final (name, sql) in v9)
          if (v8.containsKey(name) && v8[name] != sql) name,
      ],
      ['transactions'],
    );

    const prefix = 'ALTER TABLE "transactions" ADD COLUMN ';
    expect(v9AddFeeTypeColumn, startsWith(prefix));
    final column = v9AddFeeTypeColumn.substring(prefix.length);
    expect(column.split(' ').first, '"fee_type"');
    const tableCheck =
        ', CHECK((original_amount_minor IS NULL)=(original_currency IS NULL)));';
    final before = v8['transactions']!;
    expect(before, endsWith(tableCheck));
    final head = before.substring(0, before.length - tableCheck.length);
    expect(v9ByName['transactions'], '$head, $column$tableCheck');

    expect(v9AddedObjects, [
      for (final (name, sql) in v9)
        if (!v8.containsKey(name))
          (
            name,
            sql.replaceFirst('CREATE TABLE IF NOT EXISTS', 'CREATE TABLE'),
          ),
    ]);
    expect(
      {for (final (n, _) in v9AddedObjects) n},
      {...v9NewTables, 'ix_goal_entries_goal_date', 'ix_goal_entries_txn'},
    );
    for (final (_, sql) in v9AddedObjects) {
      expect(sql, isNot(contains('IF NOT EXISTS')));
      expect(sql, isNot(startsWith('DROP')));
    }
    // Additive: the backfill only writes fee_type, only on fee rows.
    for (final sql in v9FeeTypeBackfill) {
      expect(sql, startsWith('UPDATE "transactions" SET "fee_type" = '));
      expect(sql, contains("WHERE direction = 'fee' AND fee_type IS NULL"));
    }
  });

  test('the v8 helper equals the committed v8 dump', () async {
    final db = V8Database(NativeDatabase.memory(), populated: false);
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    expect(
      sameSchemaShape(await schemaShapeOf(db), await dumpShape(8)),
      isTrue,
    );
  });

  for (final background in [true, false]) {
    final mode = background ? 'background' : 'foreground';

    test('v8 → v9 through the opener: copy made then deleted, every v8 row '
        'byte-identical in every v8 column, fee_type backfilled (fx / other '
        '/ NULL), new tables empty, schema = fresh v9 = dump, FK and '
        'integrity checks clean ($mode)', () async {
      await prepareV8(world);
      final before = await snapshotV8(world);
      expect(before.rows['transactions'], hasLength(greaterThan(10)));

      final result = await world.open(
        executor: background ? defaultDbExecutor : foregroundExecutor,
      );
      final opened = result as DbOpened<AppDatabase>;
      final db = opened.db;
      addTearDown(db.close);
      expect(opened.migratedFrom, 8);
      expect(db.attemptedUpgradeFrom, 8);
      expect(await userVersionOf(db), appSchemaVersion);
      expect(world.files.migrateTmp.existsSync(), isFalse);
      expect(world.files.migratePart.existsSync(), isFalse);

      for (final t in v8SampleTables) {
        expect(await columnsOf(db, t), [
          ...before.columns[t]!,
          if (t == 'transactions') ...[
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

      final types = {
        for (final r
            in await db
                .customSelect(
                  'SELECT id, fee_type FROM transactions WHERE fee_type IS NOT NULL',
                )
                .get())
          r.read<String>('id'): r.read<String>('fee_type'),
      };
      expect(types, v8FeeRowTypes);
      final untyped = await db
          .customSelect(
            "SELECT count(*) AS n FROM transactions WHERE direction = 'fee' "
            'AND fee_type IS NULL',
          )
          .getSingle();
      expect(untyped.read<int>('n'), 0);

      for (final t in v9NewTables) {
        final n = await db
            .customSelect('SELECT count(*) AS n FROM "$t"')
            .getSingle();
        expect(n.read<int>('n'), 0, reason: t);
      }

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
    });
  }

  test('v1 → v9 through the opener: every step runs, the new tables exist '
      'and the schema equals the v9 dump', () async {
    await prepareV1(world);
    final db = openedDb(await world.open(executor: foregroundExecutor));
    addTearDown(db.close);
    expect(db.attemptedUpgradeFrom, 1);
    expect(await userVersionOf(db), appSchemaVersion);
    final live = await schemaShapeOf(db);
    expect(sameSchemaShape(live, await dumpShape(appSchemaVersion)), isTrue);
    for (final t in v9NewTables) {
      expect(await columnsOf(db, t), isNotEmpty, reason: t);
    }
    expect(await columnsOf(db, 'transactions'), contains('fee_type'));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('reopening a migrated v8 file is a plain open', () async {
    await prepareV8(world);
    await openedDb(await world.open(executor: foregroundExecutor)).close();
    final again = openedDb(await world.open(executor: foregroundExecutor));
    addTearDown(again.close);
    expect(again.attemptedUpgradeFrom, isNull);
  });

  for (final (what, extra) in [
    ('a stray goals table', ['CREATE TABLE goals (x INTEGER)']),
    (
      'a stray transactions column named fee_type',
      ['ALTER TABLE transactions ADD COLUMN fee_type TEXT'],
    ),
    (
      'a trigger that aborts the fee_type backfill',
      [
        'CREATE TRIGGER t381_block BEFORE UPDATE ON transactions '
            "BEGIN SELECT RAISE(ABORT, 'T381_BLOCK'); END",
      ],
    ),
  ]) {
    test('a failing v8 → v9 step ($what) is DB_MIGRATION_FAILED(restored): '
        'every file byte-identical, still v8, rows intact', () async {
      await prepareV8(world, extra: extra);
      final rowsBefore = await snapshotV8(world);
      final before = snapshotFiles(world.dbDir);
      final result = await world.open();
      final failed = result as DbOpenFailed;
      expect(failed.code, DbOpenFailureCode.migrationFailed);
      expect(failed.restored, isTrue);
      expect(failed.fromVersion, 8);
      expect(failed.toVersion, appSchemaVersion);
      await settle(world);
      expect(sameSnapshot(before, snapshotFiles(world.dbDir)), isTrue);
      expect(world.wipeLog, isEmpty);
      expect((await snapshotV8(world)).rows, rowsBefore.rows);
      final raw = V8Database(
        openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
      );
      addTearDown(raw.close);
      expect(await userVersionOf(raw), 8);
    });
  }
}
