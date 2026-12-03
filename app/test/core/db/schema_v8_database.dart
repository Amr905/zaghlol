// T-381: a real, populated schema-v8 file, to test the v8 → v9 step on an
// encrypted file. The schema is the committed v8 dump (a test checks the
// helper against it); the rows are the v2–v7 sample rows plus what v8 added:
// an estimated FX purchase (T-309 shape b), its FX fee row (`fxfee|` key), a
// bank fee row with no FX key, a soft-deleted fee row and a fee row whose
// key only looks like an FX key further in. All rows synthetic.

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

/// A fixed epoch-ms time (2026-11-20T10:00Z).
const int _t0 = 1795255200000;

const String _txnCols =
    'INSERT INTO transactions (id, account_id, source, direction, '
    'amount_minor, currency, original_amount_minor, original_currency, '
    'occurred_at, occurred_tz_offset_min, merchant_raw, merchant_norm, '
    'category_id, category_source, is_user_verified, dedupe_key, deleted_at, '
    'fx_rate_e9, fx_rate_source, amount_estimated, created_at, updated_at';

/// The ids of the v8 fee rows and the `fee_type` v9 must give each.
const Map<String, String> v8FeeRowTypes = {
  'fxfee8': 'fx',
  'bankfee8': 'other',
  'delfee8': 'other',
  'lookfee8': 'other',
};

/// Rows on top of the v2–v7 samples.
const List<String> v8SampleRows = [
  // An estimated USD purchase on the EGP card (T-309 shape b).
  "$_txnCols) VALUES ('fxp8', 'acc1', 'sms', 'expense', 155000, 'EGP', "
      "3100, 'USD', $_t0, 120, 'SYNTHSTORE.COM', 'synthstore com', NULL, "
      "'none', 0, 'k|fxp8', NULL, 50000000000, 'daily', 1, $_t0, $_t0)",
  // Its FX fee row, linked by the T-309 key.
  "$_txnCols) VALUES ('fxfee8', 'acc1', 'sms', 'fee', 4650, 'EGP', NULL, "
      "NULL, $_t0, 120, NULL, NULL, NULL, 'none', 0, 'fxfee|fxp8', NULL, "
      'NULL, NULL, 0, $_t0, $_t0)',
  // A bank fee message (template event `fee`), no FX key.
  "$_txnCols) VALUES ('bankfee8', 'acc1', 'sms', 'fee', 1500, 'EGP', NULL, "
      "NULL, $_t0 + 1000, 120, NULL, NULL, NULL, 'none', 0, 'k|bankfee8', "
      'NULL, NULL, NULL, 0, $_t0, $_t0)',
  // A soft-deleted fee row (still typed: the type is a fact of the row).
  "$_txnCols) VALUES ('delfee8', 'acc1', 'manual', 'fee', 700, 'EGP', NULL, "
      "NULL, $_t0 + 2000, 120, NULL, NULL, NULL, 'none', 1, NULL, $_t0 + 5, "
      'NULL, NULL, 0, $_t0, $_t0 + 5)',
  // `fxfee|` inside the key, not at its start: not an FX fee.
  "$_txnCols) VALUES ('lookfee8', 'acc1', 'sms', 'fee', 200, 'EGP', NULL, "
      "NULL, $_t0 + 3000, 120, NULL, NULL, NULL, 'none', 0, 'k|fxfee|x', "
      'NULL, NULL, NULL, 0, $_t0, $_t0)',
  // An expense whose key starts like an FX fee key: never typed.
  "$_txnCols) VALUES ('notfee8', 'acc1', 'sms', 'expense', 900, 'EGP', NULL, "
      "NULL, $_t0 + 4000, 120, NULL, NULL, NULL, 'none', 0, 'fxfee|odd', "
      'NULL, NULL, NULL, 0, $_t0, $_t0)',
];

/// A drift database at version 8: the committed v8 dump, then the sample
/// rows when [populated], then [extra].
class V8Database extends GeneratedDatabase {
  V8Database(super.executor, {this.populated = true, this.extra = const []});

  final bool populated;
  final List<String> extra;

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      for (final sql in [
        ...dumpSql(8),
        if (populated) ...[
          ...v2SampleRows,
          ...v3SampleRows,
          ...v4SampleRows,
          ...v5SampleRows,
          ...v6SampleRows,
          ...v7SampleRows,
          ...v8SampleRows,
        ],
        ...extra,
      ]) {
        await customStatement(sql);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Creates an encrypted v8 file at [file] (key seed [seed]), then closes it.
Future<void> makeV8File(
  File file, {
  int seed = 61,
  bool populated = true,
  List<String> extra = const [],
}) async {
  await file.parent.create(recursive: true);
  final db = V8Database(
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
