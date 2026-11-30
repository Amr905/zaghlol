// T-309: a real, populated schema-v7 file, to test the v7 → v8 step on an
// encrypted file. The schema is the committed v7 dump (a test checks the
// helper against it); the rows are the v2–v6 sample rows plus the two
// foreign-purchase shapes as v7 stored them (an EGP charge with its USD
// original, and a USD amount on an EGP card) and an AI-categorised row. All
// rows synthetic.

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

/// A fixed epoch-ms time (2026-11-01T10:00Z).
const int _t0 = 1793527200000;

const String _txnCols =
    'INSERT INTO transactions (id, account_id, source, direction, '
    'amount_minor, currency, original_amount_minor, original_currency, '
    'occurred_at, occurred_tz_offset_min, merchant_raw, merchant_norm, '
    'category_id, category_source, is_user_verified, created_at, updated_at';

/// Rows on top of the v2–v6 samples.
const List<String> v7SampleRows = [
  // Shape (a): the bank's EGP charge with the USD original.
  "$_txnCols) VALUES ('fxa7', 'acc1', 'sms', 'expense', 155000, 'EGP', "
      "3100, 'USD', $_t0, 120, 'SYNTHSTORE.COM', 'synthstore com', NULL, "
      "'none', 0, $_t0, $_t0)",
  // Shape (b) as v7 stored it: USD on an EGP account, no original.
  "$_txnCols) VALUES ('fxb7', 'acc1', 'sms', 'expense', 3100, 'USD', NULL, "
      "NULL, $_t0 + 60000, 120, 'SYNTHSTORE.COM', 'synthstore com', NULL, "
      "'none', 0, $_t0, $_t0)",
  "$_txnCols) VALUES ('ai7', 'acc1', 'sms', 'expense', 18500, 'EGP', NULL, "
      "NULL, $_t0, 120, 'Zawya Coffee', 'zawya coffee', 'sys:dining', 'ai', 0, "
      '$_t0, $_t0)',
];

/// A drift database at version 7: the committed v7 dump, then the sample
/// rows when [populated], then [extra].
class V7Database extends GeneratedDatabase {
  V7Database(super.executor, {this.populated = true, this.extra = const []});

  final bool populated;
  final List<String> extra;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      for (final sql in [
        ...dumpSql(7),
        if (populated) ...[
          ...v2SampleRows,
          ...v3SampleRows,
          ...v4SampleRows,
          ...v5SampleRows,
          ...v6SampleRows,
          ...v7SampleRows,
        ],
        ...extra,
      ]) {
        await customStatement(sql);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Creates an encrypted v7 file at [file] (key seed [seed]), then closes it.
Future<void> makeV7File(
  File file, {
  int seed = 61,
  bool populated = true,
  List<String> extra = const [],
}) async {
  await file.parent.create(recursive: true);
  final db = V7Database(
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
