// T-422 (FR-FEE-06): the category a fee mark keeps (transactions
// `pre_fee_category_id` / `pre_fee_category_source`, schema v10) travels in
// the backup: backup → wipe → restore gives it back, and "Not a fee" after
// the restore puts the old category back. Real encrypted databases,
// synthetic rows only.

import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/backup/application/snapshot_tables.dart';
import 'package:zaghlol/features/backup/crypto/backup_format.dart';
import 'package:zaghlol/features/backup/crypto/backup_keys.dart';

import '../../../core/db/financial_fixtures.dart' show t0;
import 'snapshot_test_support.dart';

Stream<List<int>> _stream(Uint8List b) async* {
  for (var i = 0; i < b.length; i += 50000) {
    yield b.sublist(i, i + 50000 > b.length ? b.length : i + 50000);
  }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late Phone a;
  late BackupKeys keys;

  setUp(() async {
    a = await Phone.create(seedA, 't422a');
    await populateSource(a.db);
    for (final s in [
      'INSERT INTO categories (id, system_code, name_ar, name_en, icon, '
          "color, bucket, sort) VALUES ('sys:fees', 'fees', 'رسوم', 'Fees', "
          "'fees', '#4D695C', 'obligations', 9)",
      'INSERT INTO transactions (id, account_id, source, direction, '
          'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
          'category_id, category_source, created_at, updated_at) VALUES '
          "('mk1', 'acc1', 'manual', 'expense', 4200, 'EGP', $t0, 120, "
          "'sys:food', 'catalog', $t0, $t0)",
    ]) {
      await a.db.customStatement(s);
    }
    keys = await a.cipher.createKey(passphrase);
  });

  tearDown(() async {
    keys.zeroize();
    await a.dispose();
  });

  test('the kept category survives backup → wipe → restore, and "Not a '
      'fee" after the restore puts it back', () async {
    final dao = TransactionsDao(a.db);
    expect(await dao.markAsFee('mk1', 'card', at: t0 + 1), 1);
    final before = await dump(a.db, backedUpTables);
    final file = await collectBytes(
      a.service().write(
        keys,
        seq: 1,
        platform: BackupPlatform.android,
        appVersion: '1.0.0+1',
        chunkSize: minChunkSize,
      ),
    );

    await a.db.customStatement(
      'UPDATE transactions SET pre_fee_category_id = NULL, '
      'pre_fee_category_source = NULL',
    );
    expect(await dump(a.db, backedUpTables), isNot(before));

    final outcome = await a.service().restore(_stream(file), passphrase);
    expect(outcome.schemaVersion, appSchemaVersion);
    expect(await dump(a.db, backedUpTables), before);
    var r = (await dao.byId('mk1'))!;
    expect(
      (r.categoryId, r.preFeeCategoryId, r.preFeeCategorySource),
      ('sys:fees', 'sys:food', 'catalog'),
    );

    expect(await dao.unmarkFee('mk1', at: t0 + 2), 1);
    r = (await dao.byId('mk1'))!;
    expect((r.categoryId, r.categorySource), ('sys:food', 'catalog'));
  });
}
