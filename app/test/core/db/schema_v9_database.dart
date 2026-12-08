// T-422: a real, populated schema-v9 file, to test the v9 → v10 step on an
// encrypted file. The schema is the committed v9 dump (a test checks the
// helper against it); the rows are the v2–v8 sample rows plus what v9
// added: the Fees category, a fee row the user marked before v10 (moved to
// Fees by hand, typed `card`), a parser fee row and a fee note. All rows
// synthetic.

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:zaghlol/core/db/encrypted_open.dart';
import 'package:zaghlol/core/db/key_bootstrap.dart' show DbKeyMaterial;

import '../../support/synthetic_key.dart';
import 'app_database_test.dart' show dumpSql;
import 'schema_v2_database.dart' show v2SampleRows;
import 'schema_v3_database.dart' show v3SampleRows;
import 'schema_v4_database.dart' show v4SampleRows;
import 'schema_v5_database.dart' show v5SampleRows;
import 'schema_v6_database.dart' show v6SampleRows;
import 'schema_v7_database.dart' show v7SampleRows;
import 'schema_v8_database.dart' show v8SampleRows;

/// A fixed epoch-ms time (2026-12-01T10:00Z).
const int _t0 = 1796119200000;

const String _txnCols =
    'INSERT INTO transactions (id, account_id, source, direction, '
    'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
    'category_id, category_source, is_user_verified, dedupe_key, fee_type, '
    'created_at, updated_at';

/// Rows on top of the v2–v8 samples.
const List<String> v9SampleRows = [
  'INSERT INTO categories (id, system_code, name_ar, name_en, icon, color, '
      "bucket, sort) VALUES ('sys:fees', 'fees', 'مصاريف بنكية', 'Fees', "
      "'fees', '#4D695C', 'obligations', 40)",
  // Marked by the user before v10 (T-391): a fee, verified, in Fees.
  "$_txnCols) VALUES ('mark9', 'acc1', 'manual', 'fee', 2500, 'EGP', $_t0, "
      "120, 'sys:fees', 'user', 1, NULL, 'card', $_t0, $_t0)",
  // A parser fee row.
  "$_txnCols) VALUES ('pfee9', 'acc1', 'sms', 'fee', 300, 'EGP', $_t0, 120, "
      "'sys:fees', 'heuristic', 0, 'k|pfee9', 'transfer', $_t0, $_t0)",
  "INSERT INTO fee_notes (txn_id, fee_minor, currency, fee_type) VALUES "
      "('e1', 150, 'EGP', 'atm')",
];

/// A drift database at version 9: the committed v9 dump, then the sample
/// rows when [populated], then [extra].
class V9Database extends GeneratedDatabase {
  V9Database(super.executor, {this.populated = true, this.extra = const []});

  final bool populated;
  final List<String> extra;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      for (final sql in [
        ...dumpSql(9),
        if (populated) ...[
          ...v2SampleRows,
          ...v3SampleRows,
          ...v4SampleRows,
          ...v5SampleRows,
          ...v6SampleRows,
          ...v7SampleRows,
          ...v8SampleRows,
          ...v9SampleRows,
        ],
        ...extra,
      ]) {
        await customStatement(sql);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Creates an encrypted v9 file at [file] (key seed [seed]), then closes it.
Future<void> makeV9File(
  File file, {
  int seed = 61,
  bool populated = true,
  List<String> extra = const [],
}) async {
  await file.parent.create(recursive: true);
  final db = V9Database(
    openEncryptedExecutor(
      file,
      DbKeyMaterial.copyOf(syntheticKeyBytes(seed)),
      inBackground: false,
    ),
    populated: populated,
    extra: extra,
  );
  await db.customSelect('SELECT 1').get();
  await db.close();
}
