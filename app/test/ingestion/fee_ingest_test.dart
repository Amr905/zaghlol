// T-390 (D-104, BR-FEE-01/02): fee type on fee rows, notes for fees stated
// inside the amount, re-parse retyping. Real bundled registry; synthetic
// messages.
// Negative proofs: (1) an included fee never creates a second transaction;
// (2) spend totals are identical with included fees; (3) a replayed message
// adds no second fee.

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/features/ingestion/application/reparse.dart';
import 'package:zaghlol/features/ingestion/data/drift_ingest_store.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_types.dart';
import 'package:zaghlol/ingestion/bundled_registry.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart' hide CategorySource;

import '../features/ingestion/support/ingest_harness.dart';

const String _atm =
    'NBE: ATM withdrawal EGP 1005.00 incl. fee EGP 5.00 with card **4567. '
    'Avl Bal EGP 5000.00';
const String _atm2 =
    'NBE: ATM withdrawal EGP 2010.00 incl. fee EGP 10.00 with card **4567. '
    'Avl Bal EGP 3000.00';
const String _fx =
    'NBE: Purchase of USD 31.00 at SYNTHSTORE.COM with NBE Visa **4567 '
    '(EGP 1,550.00). FX fee EGP 46.50. Avl Bal EGP 5000.00';
const String _transferFee =
    'NBE: Transfer fee EGP 5.00 charged to card **4567.';
const String _otherFee =
    'NBE: Service charge EGP 12.00 charged to card **4567.';

final int _rx = DateTime.utc(2026, 10, 23, 8).millisecondsSinceEpoch;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late IngestWorld w;
  late Registry registry;

  setUp(() async {
    registry = await preloadBundledRegistry();
    w = await IngestWorld.open();
    addTearDown(w.close);
  });

  Future<IngestBatchResult> ingest(String id, String body, {int? rx}) =>
      w.useCase(registry: registry)([
        sms(id, body, source: 'NBE', rx: rx ?? _rx),
      ]);

  Future<ReparseSummary> reparse() {
    final ingest = w.useCase(registry: registry);
    return ReparseJob(
      store: DriftIngestStore(w.db),
      ingest: ingest,
      registryVersion: registry.registryVersion + 100,
      diag: w.diag,
    ).run();
  }

  Future<List<Map<String, Object?>>> notes() =>
      w.rows('SELECT * FROM fee_notes ORDER BY txn_id');
  Future<List<Map<String, Object?>>> feeRows() =>
      w.rows("SELECT * FROM transactions WHERE direction = 'fee' ORDER BY id");

  group('new fee rows carry a type', () {
    test('a separate fx fee row is typed fx and has no note', () async {
      await ingest('a', _fx);
      final fees = await feeRows();
      expect(fees, hasLength(1));
      expect(fees.single['fee_type'], 'fx');
      expect(fees.single['amount_minor'], 4650);
      expect(await notes(), isEmpty);
    });

    test('fee notices are typed by their template or keywords', () async {
      await ingest('a', _transferFee, rx: _rx);
      await ingest('b', _otherFee, rx: _rx + 60000);
      final fees = await feeRows();
      expect(fees.map((r) => r['fee_type']).toSet(), {'transfer', 'other'});
      expect(await notes(), isEmpty);
    });

    test('non-fee rows have no fee type', () async {
      await ingest('a', _atm);
      final t = await w.txns();
      expect(t.single['fee_type'], isNull);
    });
  });

  group('included fees are notes', () {
    test('one transaction, one note on it (negative proof 1)', () async {
      final r = await ingest('a', _atm);
      expect(r.outcomes['a'], isA<IngestInserted>());
      final txns = await w.txns();
      expect(txns, hasLength(1));
      expect(txns.single['direction'], isNot('fee'));
      expect(await feeRows(), isEmpty);
      final n = await notes();
      expect(n, hasLength(1));
      expect(n.single['txn_id'], txns.single['id']);
      expect(n.single['fee_minor'], 500);
      expect(n.single['currency'], 'EGP');
      // T-434: the message doesn't say another bank's machine.
      expect(n.single['fee_type'], 'other');
    });

    test('spend totals equal the stated amounts (negative proof 2)', () async {
      await ingest('a', _atm);
      await ingest('b', _atm2, rx: _rx + 60000);
      final s = await w.rows(
        'SELECT coalesce(sum(amount_minor), 0) AS s, count(*) AS c '
        "FROM transactions WHERE deleted_at IS NULL AND direction <> 'income'",
      );
      expect(s.single['s'], 100500 + 201000);
      expect(s.single['c'], 2);
      expect(await notes(), hasLength(2));
    });

    test('a replayed message adds no second fee (negative proof 3)', () async {
      await ingest('a', _atm);
      final again = await ingest('b', _atm, rx: _rx + 1000);
      expect(again.outcomes['b'], isA<IngestDuplicate>());
      expect(await w.txns(), hasLength(1));
      expect(await notes(), hasLength(1));
      expect(await feeRows(), isEmpty);
    });
  });

  group('re-parse (FU-484)', () {
    test('a template change adds no fee row and keeps one note', () async {
      await ingest('a', _atm);
      await w.db.customUpdate(
        'UPDATE raw_messages SET registry_version = 1, template_version = 1',
      );
      await reparse();
      expect(await w.txns(), hasLength(1));
      expect(await feeRows(), isEmpty);
      expect(await notes(), hasLength(1));
    });

    test('an unchanged template adds no fee row and keeps one note', () async {
      await ingest('a', _atm);
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect(await w.txns(), hasLength(1));
      expect(await feeRows(), isEmpty);
      expect(await notes(), hasLength(1));
    });

    test('a message stored before the note existed gets exactly one', () async {
      await ingest('a', _atm);
      await w.db.customUpdate('DELETE FROM fee_notes');
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect(await w.txns(), hasLength(1));
      expect(await feeRows(), isEmpty);
      final n = await notes();
      expect(n, hasLength(1));
      expect(n.single['fee_type'], 'other');
    });

    test('an old `other` fee row takes the type of its message', () async {
      await ingest('a', _transferFee);
      await w.db.customUpdate(
        "UPDATE transactions SET fee_type = 'other'; "
        'UPDATE raw_messages SET registry_version = 1;',
      );
      await reparse();
      expect((await feeRows()).single['fee_type'], 'transfer');
      expect(await w.txns(), hasLength(1));
    });

    test('a user-verified fee row keeps its type', () async {
      await ingest('a', _transferFee);
      await w.db.customUpdate(
        "UPDATE transactions SET fee_type = 'other', is_user_verified = 1",
      );
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect((await feeRows()).single['fee_type'], 'other');
    });

    test('an fx fee row is not retyped', () async {
      await ingest('a', _fx);
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect((await feeRows()).single['fee_type'], 'fx');
      expect(await feeRows(), hasLength(1));
    });

    // T-391 (FU-506): the user's choices survive a re-parse.
    test('a type the user set through the DAO survives re-parse', () async {
      await ingest('a', _transferFee);
      final id = (await feeRows()).single['id']! as String;
      expect(
        await TransactionsDao(w.db).setFeeType(id, FeeTypeCode.other, at: 1),
        1,
      );
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      final row = (await feeRows()).single;
      expect(row['fee_type'], 'other');
      expect(row['is_user_verified'], 1);
    });

    test('a note the user retyped is not rewritten', () async {
      await ingest('a', _atm);
      final id = (await notes()).single['txn_id']! as String;
      await FeeNotesDao(w.db).setType(id, FeeTypeCode.card);
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect((await notes()).single['fee_type'], 'card');
    });

    test('a note the user removed is not written back', () async {
      await ingest('a', _atm);
      final id = (await notes()).single['txn_id']! as String;
      await FeeNotesDao(w.db).delete(id);
      // What FeesRepository.removeNote does to the parent.
      await w.db.customUpdate('UPDATE transactions SET is_user_verified = 1');
      await w.db.customUpdate('UPDATE raw_messages SET registry_version = 1');
      await reparse();
      expect(await notes(), isEmpty);
      expect(await w.txns(), hasLength(1));
    });
  });

  // T-434 (verify-real-screens row 9): fee rows from SMS land in Fees, and
  // an ATM fee is "ATM at another bank" only when the message says so.
  group('fee rows at ingest (T-434)', () {
    test('a fee notice is saved in Fees when the category exists', () async {
      await w.db
          .into(w.db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'sys:fees',
              systemCode: const Value('fees'),
              nameAr: 'fees',
              nameEn: 'fees',
              icon: 'x',
              color: '#000000',
              bucket: 'obligations',
              sort: 1,
            ),
          );
      await ingest('a', _transferFee);
      await ingest('b', _otherFee, rx: _rx + 60000);
      for (final f in await feeRows()) {
        expect(
          [f['category_id'], f['category_source']],
          ['sys:fees', 'heuristic'],
        );
      }
      expect(await feeRows(), hasLength(2));
    });

    test('without the Fees category the fee row stays uncategorised', () async {
      await ingest('a', _transferFee);
      final f = (await feeRows()).single;
      expect([f['category_id'], f['category_source']], [null, 'none']);
    });

    test('an own-bank ATM fee is not typed "ATM at another bank"', () async {
      await ingest('a', _atm);
      await ingest(
        'b',
        'NBE: ATM fee EGP 12.00 charged to card **4567.',
        rx: _rx + 60000,
      );
      expect((await notes()).single['fee_type'], 'other');
      expect((await feeRows()).single['fee_type'], 'other');
    });
  });

  // T-434 (FR-FEE-06): the user's mark (row in Fees, old category kept) and
  // "Not a fee" (old category back) both survive a re-parse.
  group('re-parse keeps the fee category choice (T-434)', () {
    const purchase =
        'BM: Purchase of EGP 50.00 with card ****8901 at GOURMET. '
        'Avl Bal EGP 15,200.50';

    Future<void> category(String id) => w.db
        .into(w.db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            systemCode: Value(id.substring(4)),
            nameAr: id,
            nameEn: id,
            icon: 'x',
            color: '#000000',
            bucket: 'wants',
            sort: 1,
          ),
        );

    Future<Map<String, Object?>> row(String id) async =>
        (await w.rows("SELECT * FROM transactions WHERE id = '$id'")).single;

    test('marked stays in Fees; unmarked stays in its old category '
        '(re-parse keeps)', () async {
      await category('sys:fees');
      await category('sys:dining');
      final r = await w.useCase(registry: registry)([
        sms('a', purchase, source: 'BanqueMisr', rx: _rx),
      ]);
      expect(r.outcomes['a'], isA<IngestInserted>());
      final id = (await w.txns()).single['id']! as String;
      final dao = TransactionsDao(w.db);
      await w.db.customUpdate(
        "UPDATE transactions SET category_id = 'sys:dining', "
        "category_source = 'catalog', is_user_verified = 0",
      );
      expect(await dao.markAsFee(id, FeeTypeCode.card, at: 1), 1);

      await w.db.customUpdate(
        'UPDATE raw_messages SET registry_version = 1, template_version = 1',
      );
      await reparse();
      var t = await row(id);
      expect(
        [t['direction'], t['fee_type'], t['category_id'], t['category_source']],
        ['fee', 'card', 'sys:fees', 'user'],
      );
      expect(
        [t['pre_fee_category_id'], t['pre_fee_category_source']],
        ['sys:dining', 'catalog'],
      );

      expect(await dao.unmarkFee(id, at: 2), 1);
      await w.db.customUpdate(
        'UPDATE raw_messages SET registry_version = 1, template_version = 1',
      );
      await reparse();
      t = await row(id);
      expect(
        [t['direction'], t['fee_type'], t['category_id'], t['category_source']],
        ['expense', null, 'sys:dining', 'catalog'],
      );
      expect(t['is_user_verified'], 1);
      expect(await w.txns(), hasLength(1));
    });
    test('an uncategorised row put back by "Not a fee" is not filled in by '
        'a re-parse, even with a matching rule (T-434 '
        're-parse keeps)', () async {
      await category('sys:fees');
      await category('sys:dining');
      final r = await w.useCase(registry: registry)([
        sms('a', purchase, source: 'BanqueMisr', rx: _rx),
      ]);
      expect(r.outcomes['a'], isA<IngestInserted>());
      final id = (await w.txns()).single['id']! as String;
      final norm = (await row(id))['merchant_norm']! as String;
      final dao = TransactionsDao(w.db);
      expect(await dao.markAsFee(id, FeeTypeCode.card, at: 1), 1);
      expect(await dao.unmarkFee(id, at: 2), 1);
      await w.db.customStatement(
        'INSERT INTO merchant_rules (id, match_kind, match_value, '
        "category_id, created_at) VALUES ('r1', 'merchant_norm', '$norm', "
        "'sys:dining', 1)",
      );
      await w.db.customUpdate(
        'UPDATE raw_messages SET registry_version = 1, template_version = 1',
      );
      await reparse();
      final t = await row(id);
      expect(
        [t['direction'], t['category_id'], t['category_source']],
        ['expense', null, 'none'],
      );
    });
  });
}
