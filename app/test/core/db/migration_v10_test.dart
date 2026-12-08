// T-434 (FR-FEE-06): the real v9 → v10 step on an encrypted file through the
// app's opener: the pre-migration copy is made and deleted; every v9 row
// survives byte for byte (rowid, type, value) in every v9 column; the two
// `pre_fee_category_*` columns are appended and NULL on every row; the
// migrated schema equals a fresh v10 and the committed v10 dump; FK and
// integrity checks are clean. A fee the user marked before v10 is "never
// marked" for the new columns, so "Not a fee" makes it uncategorised. v1 →
// v10 lands on the dump. A failing step is rolled back byte for byte. Also:
// the frozen step equals the dumps. Keys and data synthetic.

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/app_database_opener.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/db/encrypted_open.dart';
import 'package:zaghlol/core/db/migrations/v10_fee_category.dart';
import 'package:zaghlol/core/db/schema_shape.dart';

import '../../support/fake_secret_store.dart';
import '../../support/file_snapshot.dart';
import 'db_open_harness.dart';
import 'migration_harness_test.dart' show settle;
import 'migration_v2_test.dart' show dumpShape, freshShape, prepareV1;
import 'migration_v3_test.dart' show dumpEntries;
import 'migration_v7_test.dart' show columnsOf, exactRows, v6SampleTables;
import 'schema_v9_database.dart';
import 'v10_columns.dart';

/// Every table of a v9 file the samples fill.
final List<String> v9SampleTables = [...v6SampleTables, 'fee_notes'];

Future<void> prepareV9(DbWorld world, {List<String> extra = const []}) async {
  final first = openedDb(await world.open(executor: foregroundExecutor));
  await first.close();
  for (final f in world.dbDir.listSync()) {
    f.deleteSync();
  }
  await makeV9File(world.mainFile, extra: extra);
}

typedef V9Snapshot = ({
  Map<String, List<String>> columns,
  Map<String, List<String>> rows,
});

Future<V9Snapshot> snapshotV9(DbWorld world) async {
  final raw = V9Database(
    openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
  );
  try {
    final columns = <String, List<String>>{};
    final rows = <String, List<String>>{};
    for (final t in v9SampleTables) {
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
    world = await DbWorld.create(FakeSecretStore(), tag: 't434_mig');
  });

  tearDown(() => world.dispose());

  test('the frozen v9 → v10 step: the one changed object is transactions, '
      'whose v10 SQL is the v9 SQL plus exactly the two columns, in order, '
      'before the table CHECK; nothing is added or dropped', () {
    final v9 = {for (final (n, s) in dumpEntries(9)) n: s};
    final v10 = dumpEntries(10);
    final v10ByName = {for (final (n, s) in v10) n: s};
    expect(v10ByName.keys.toSet(), v9.keys.toSet());
    expect(
      [
        for (final (name, sql) in v10)
          if (v9[name] != sql) name,
      ],
      ['transactions'],
    );
    const prefix = 'ALTER TABLE "transactions" ADD COLUMN ';
    for (final sql in v10AddTransactionColumns) {
      expect(sql, startsWith(prefix));
    }
    final columns = [
      for (final sql in v10AddTransactionColumns) sql.substring(prefix.length),
    ];
    expect(
      [for (final c in columns) c.split(' ').first],
      [for (final c in v10TransactionColumns) '"$c"'],
    );
    const tableCheck =
        ', CHECK((original_amount_minor IS NULL)=(original_currency IS NULL)));';
    final before = v9['transactions']!;
    expect(before, endsWith(tableCheck));
    final head = before.substring(0, before.length - tableCheck.length);
    expect(
      v10ByName['transactions'],
      '$head, ${columns.join(', ')}$tableCheck',
    );
  });

  test('the v9 helper equals the committed v9 dump', () async {
    final db = V9Database(NativeDatabase.memory(), populated: false);
    addTearDown(db.close);
    await db.customSelect('SELECT 1').get();
    expect(
      sameSchemaShape(await schemaShapeOf(db), await dumpShape(9)),
      isTrue,
    );
  });

  for (final background in [true, false]) {
    final mode = background ? 'background' : 'foreground';

    test('v9 → v10 through the opener: copy made then deleted, every v9 row '
        'byte-identical in every v9 column, new columns NULL, schema = fresh '
        'v10 = dump, FK and integrity checks clean ($mode)', () async {
      await prepareV9(world);
      final before = await snapshotV9(world);
      expect(before.rows['transactions'], hasLength(greaterThan(10)));

      final result = await world.open(
        executor: background ? defaultDbExecutor : foregroundExecutor,
      );
      final opened = result as DbOpened<AppDatabase>;
      final db = opened.db;
      addTearDown(db.close);
      expect(opened.migratedFrom, 9);
      expect(await userVersionOf(db), 10);
      expect(appSchemaVersion, 10);
      expect(world.files.migrateTmp.existsSync(), isFalse);
      expect(world.files.migratePart.existsSync(), isFalse);

      for (final t in v9SampleTables) {
        expect(await columnsOf(db, t), [
          ...before.columns[t]!,
          if (t == 'transactions') ...v10TransactionColumns,
        ], reason: t);
        expect(
          await exactRows(db, t, before.columns[t]!),
          before.rows[t],
          reason: t,
        );
      }
      final set = await db
          .customSelect(
            'SELECT count(*) AS n FROM transactions WHERE '
            'pre_fee_category_source IS NOT NULL OR '
            'pre_fee_category_id IS NOT NULL',
          )
          .getSingle();
      expect(set.read<int>('n'), 0);

      final live = await schemaShapeOf(db);
      expect(sameSchemaShape(live, await freshShape()), isTrue);
      expect(sameSchemaShape(live, await dumpShape(10)), isTrue);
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

  test('a fee marked before v10 has nothing kept: "Not a fee" makes it '
      'uncategorised; a new mark then round-trips its category', () async {
    await prepareV9(world);
    final db = openedDb(await world.open(executor: foregroundExecutor));
    addTearDown(db.close);
    final txns = TransactionsDao(db);
    expect(await txns.unmarkFee('mark9', at: 1), 1);
    var row = (await txns.byId('mark9'))!;
    expect(
      (row.direction, row.categoryId, row.categorySource),
      ('expense', null, 'none'),
    );
    await txns.updateById(
      'mark9',
      const TransactionsCompanion(
        categoryId: Value('sys:food'),
        categorySource: Value('user'),
      ),
    );
    expect(await txns.markAsFee('mark9', 'card', at: 2), 1);
    expect((await txns.byId('mark9'))!.categoryId, 'sys:fees');
    expect(await txns.unmarkFee('mark9', at: 3), 1);
    row = (await txns.byId('mark9'))!;
    expect((row.categoryId, row.categorySource), ('sys:food', 'user'));
  });

  test('v1 → v10 through the opener: every step runs and the schema equals '
      'the v10 dump', () async {
    await prepareV1(world);
    final db = openedDb(await world.open(executor: foregroundExecutor));
    addTearDown(db.close);
    expect(db.attemptedUpgradeFrom, 1);
    expect(await userVersionOf(db), 10);
    expect(
      sameSchemaShape(await schemaShapeOf(db), await dumpShape(10)),
      isTrue,
    );
    expect(
      await columnsOf(db, 'transactions'),
      containsAllInOrder(v10TransactionColumns),
    );
  });

  for (final (what, extra) in [
    (
      'a stray transactions column named pre_fee_category_id',
      ['ALTER TABLE transactions ADD COLUMN pre_fee_category_id TEXT'],
    ),
    (
      'a stray transactions column named pre_fee_category_source',
      ['ALTER TABLE transactions ADD COLUMN pre_fee_category_source TEXT'],
    ),
  ]) {
    test('a failing v9 → v10 step ($what) is DB_MIGRATION_FAILED(restored): '
        'every file byte-identical, still v9, rows intact', () async {
      await prepareV9(world, extra: extra);
      final rowsBefore = await snapshotV9(world);
      final before = snapshotFiles(world.dbDir);
      final result = await world.open();
      final failed = result as DbOpenFailed;
      expect(failed.code, DbOpenFailureCode.migrationFailed);
      expect(failed.restored, isTrue);
      expect(failed.fromVersion, 9);
      expect(failed.toVersion, 10);
      await settle(world);
      expect(sameSnapshot(before, snapshotFiles(world.dbDir)), isTrue);
      expect(world.wipeLog, isEmpty);
      expect((await snapshotV9(world)).rows, rowsBefore.rows);
      final raw = V9Database(
        openEncryptedExecutor(world.mainFile, keyOf(61), inBackground: false),
      );
      addTearDown(raw.close);
      expect(await userVersionOf(raw), 9);
    });
  }
}
