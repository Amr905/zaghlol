// T-030: the first-launch seed loader on an encrypted database (host
// sqlite3mc). Covers the acceptance criteria: 14 system categories in AR/EN,
// load time, tampered seed rejected (no write), plus idempotence, the
// never-overwrite rule, rollback and the gzip cap. Catalog text is the
// bundled brand list; nothing here is user data.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, Variable;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/ingestion/ingestion_pause_gate.dart';
import 'package:zaghlol/core/catalog/catalog_seed_loader.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/catalog_dao.dart';
import 'package:zaghlol/core/db/daos/categories_dao.dart';
import 'package:zaghlol/core/db/db_errors.dart';
import 'package:zaghlol_catalog/zaghlol_catalog.dart';

import '../db/financial_fixtures.dart';

class _FileSource implements CatalogSeedSource {
  _FileSource({this.gz, this.sig});

  final Uint8List? gz;
  final String? sig;
  int reads = 0;

  @override
  Future<Uint8List> readGzip() async {
    reads++;
    return gz ?? File('assets/catalog/catalog_seed.json.gz').readAsBytesSync();
  }

  @override
  Future<String> readSignature() async =>
      sig ?? File('assets/catalog/catalog_seed.json.sig').readAsStringSync();
}

/// The dev key (tools/catalog_build/dev): lets a test sign its own seeds.
final SeedSigner _devSigner = SeedSigner(
  kid: 's0000a',
  d: Uint8List.fromList(
    base64Url.decode(
      base64Url.normalize('nZbg9AqqNwREn0tWmsTKd5DdIcXTXbXTFlakZwfjIkY'),
    ),
  ),
);

Uint8List _bundledJson() => Uint8List.fromList(
  gzip.decode(File('assets/catalog/catalog_seed.json.gz').readAsBytesSync()),
);

_FileSource _signed(Uint8List json) => _FileSource(
  gz: Uint8List.fromList(gzip.encode(json)),
  sig: _devSigner.sign(json),
);

Future<String?> _codeOf(Future<Object?> Function() f) async {
  try {
    await f();
    return null;
  } on CatalogSeedException catch (e) {
    return e.code;
  }
}

Future<int> _count(AppDatabase db, String table) async {
  final row = await db
      .customSelect('SELECT count(*) AS n FROM $table')
      .getSingle();
  return row.read<int>('n');
}

Future<void> _expectEmptyCatalog(AppDatabase db) async {
  for (final t in [
    'categories',
    'catalog_merchants',
    'catalog_aliases',
    'catalog_keywords',
    'catalog_meta',
  ]) {
    expect(await _count(db, t), 0, reason: t);
  }
}

void main() {
  late EncryptedDb edb;
  late AppDatabase db;

  setUp(() async {
    edb = await EncryptedDb.open();
    db = edb.db;
  });
  tearDown(() => edb.close());

  CatalogSeedLoader loader(
    CatalogSeedSource source, {
    List<SeedTrustedKey>? keys,
    bool allowDevKeys = true,
  }) => CatalogSeedLoader(
    db: db,
    source: source,
    trustedKeys: keys ?? bundledSeedKeys(),
    allowDevKeys: allowDevKeys,
    clock: () => DateTime.utc(2026, 11, 11, 8),
  );

  group('first launch', () {
    test('loads the bundled seed: 17 system categories in AR and EN', () async {
      final result = await loader(_FileSource()).loadIfNeeded();
      expect(result.outcome, CatalogSeedOutcome.loaded);
      expect(result.version, 1);

      final rows = await CategoriesDao(db).active();
      expect(rows.length, 17);
      expect([for (final r in rows) r.sort], [for (var i = 1; i <= 17; i++) i]);
      expect(
        rows.every((r) => !r.isCustom.isOdd && r.systemCode != null),
        isTrue,
      );
      expect(rows.first.id, 'sys:groceries');
      expect(rows.first.nameAr, 'خزين البيت والسوبرماركت');
      expect(rows.first.nameEn, 'Groceries & Supermarkets');
      expect(rows[13].id, 'sys:income');
      expect(rows[15].id, 'sys:instapay');
      expect(rows.last.id, 'sys:fees');
      expect(rows.last.nameAr, 'رسوم ومصاريف بنكية');
      expect(rows.last.nameEn, 'Bank fees');
      expect(rows[13].nameAr, 'مرتب ودخل وكاش باك');
      expect(rows[13].nameEn, 'Income, Salary & Refunds');
      expect(rows[13].bucket, 'income');
      expect(rows[14].nameEn, 'Cash');
      expect(rows[15].nameAr, 'إنستاباي');
      expect(
        {for (final r in rows) r.bucket},
        {
          'needs', 'wants', 'obligations', 'savings', 'income', 'giving', //
        },
      );
    });

    test('records version, time and signing key', () async {
      await loader(_FileSource()).loadIfNeeded();
      final meta = await CatalogDao(db).meta();
      expect(meta!.version, 1);
      expect(meta.signatureKid, 's0000a');
      expect(
        meta.appliedAt,
        DateTime.utc(2026, 11, 11, 8).millisecondsSinceEpoch,
      );
    });

    test(
      'merchants, aliases and keywords are usable by the categorizer',
      () async {
        await loader(_FileSource()).loadIfNeeded();
        final dao = CatalogDao(db);
        final ezaby = await dao.aliasesEqualTo('ezaby');
        expect(ezaby, hasLength(1));
        final merchant = await dao.merchantById(ezaby.single.merchantId);
        expect(merchant!.canonical, 'El Ezaby Pharmacy');
        expect(merchant.categoryCode, 'health');
        expect(merchant.version, 1);
        // The attached-article spelling is a separate alias (FU-066).
        expect(await dao.aliasesEqualTo('elabd'), hasLength(1));
        // Trigram candidates work on the loaded aliases.
        final near = await dao.aliasCandidates('carefour');
        expect(near, isNotEmpty);
        expect(await dao.keywordsOf('ar'), isNotEmpty);
        expect(await dao.keywordsOf('en'), isNotEmpty);
        await edb.db.customStatement(
          "INSERT INTO catalog_alias_fts (catalog_alias_fts, rank) VALUES ('integrity-check', 1)",
        );
      },
    );

    test('loading takes well under a second', () async {
      final sw = Stopwatch()..start();
      await loader(_FileSource()).loadIfNeeded();
      sw.stop();
      // ignore: avoid_print
      print('seed load (verify + apply, host): ${sw.elapsedMilliseconds} ms');
      expect(sw.elapsedMilliseconds, lessThan(1000));
    }, tags: 'benchmark');

    test('a 600-merchant, 3000-alias seed also loads under a second', () async {
      final ops = <SeedOp>[
        const SeedCategory(
          code: 'groceries',
          nameAr: 'بقالة',
          nameEn: 'Groceries',
          icon: 'cart',
          color: '#174C4F',
          bucket: 'needs',
          sort: 1,
        ),
        for (var i = 1; i <= 600; i++)
          SeedMerchant(
            id: i,
            canonical: 'Merchant $i',
            nameAr: 'تاجر $i',
            category: 'groceries',
          ),
        for (var i = 1; i <= 600; i++)
          for (var j = 0; j < 5; j++)
            SeedAlias(merchantId: i, alias: 'm$i v$j', match: 'prefix'),
      ];
      final json = CatalogSeed.validated(version: 1, ops: ops).encode();
      final sw = Stopwatch()..start();
      await loader(_signed(json)).loadIfNeeded();
      sw.stop();
      // ignore: avoid_print
      print(
        '600 merchants / 3000 aliases (host): ${sw.elapsedMilliseconds} ms',
      );
      expect(await _count(db, 'catalog_aliases'), 3000);
      expect(sw.elapsedMilliseconds, lessThan(1000));
    }, tags: 'benchmark');
  });

  group('later launches', () {
    test('a second load of the same seed changes nothing', () async {
      await loader(_FileSource()).loadIfNeeded();
      final source = _FileSource();
      final again = await loader(source).loadIfNeeded();
      expect(again.outcome, CatalogSeedOutcome.alreadyPresent);
      expect(await _count(db, 'catalog_merchants'), greaterThan(100));
    });

    test('a catalog the sync already advanced is never overwritten', () async {
      final dao = CatalogDao(db);
      await dao.setMeta(version: 5, appliedAt: t0, signatureKid: 's0001a');
      final result = await loader(_FileSource()).loadIfNeeded();
      expect(result.outcome, CatalogSeedOutcome.alreadyPresent);
      expect(result.version, 5);
      expect(await _count(db, 'catalog_merchants'), 0);
      expect((await dao.meta())!.signatureKid, 's0001a');
    });

    test(
      'an install seeded before Cash and InstaPay gets both, once',
      () async {
        await CatalogDao(db)
            .setMeta(version: 9, appliedAt: t0, signatureKid: 'k');
        await loader(_FileSource()).loadIfNeeded();
        await loader(_FileSource()).loadIfNeeded();
        final cash = await db.select(db.categories).get();
        expect({for (final c in cash) c.id}, {'sys:cash', 'sys:instapay'});
        final c = cash.firstWhere((c) => c.id == 'sys:cash');
        expect((c.nameAr, c.nameEn), ('كاش', 'Cash'));
      },
    );

    test('FU-256: a changed seed adds the new rows to an old install and '
        'leaves user rows, synced rows and the rest alone', () async {
      // Install with the old seed: the bundled one minus two keywords and a
      // merchant.
      final map =
          jsonDecode(utf8.decode(_bundledJson())) as Map<String, Object?>;
      final ops = (map['ops'] as List).cast<Map<String, Object?>>();
      final dropped = ops.lastWhere((o) => o['t'] == 'keyword');
      final droppedKey = dropped['keyword'] as String;
      final gone = ops.lastWhere((o) => o['t'] == 'merchant');
      final goneId = gone['id'] as int;
      map['ops'] = [
        for (final o in ops)
          if (!identical(o, dropped) &&
              !identical(o, gone) &&
              !(o['t'] == 'alias' && o['merchantId'] == goneId))
            o,
      ];
      final old = _signed(Uint8List.fromList(utf8.encode(jsonEncode(map))));
      await loader(old).loadIfNeeded();
      final dao = CatalogDao(db);
      expect(
        (await dao.allKeywords()).any((k) => k.keywordNorm == droppedKey),
        isFalse,
      );
      expect(await dao.merchantById(goneId), isNull);

      // A synced change to an existing seed row, a user category and rule.
      final first = (await db.select(db.catalogMerchants).get()).first;
      await dao.upsertMerchant(
        CatalogMerchantsCompanion(
          id: Value(first.id),
          canonical: const Value('Synced Name'),
          categoryCode: Value(first.categoryCode),
          version: const Value(1),
        ),
      );
      final userCat = 'user-cat-1';
      await db.customStatement(
        'INSERT INTO categories (id, name_ar, name_en, icon, color, bucket, '
        "sort, is_archived) VALUES ('$userCat', 'س', 'Mine', 'x', '#000000', "
        "'wants', 99, 0)",
      );
      final cats = await _count(db, 'categories');

      final result = await loader(_FileSource()).loadIfNeeded();
      expect(result.outcome, CatalogSeedOutcome.upgraded);
      expect(
        (await dao.allKeywords()).any((k) => k.keywordNorm == droppedKey),
        isTrue,
      );
      expect(await dao.merchantById(goneId), isNotNull);
      expect(await dao.aliasesEqualTo('carrefour'), isNotEmpty);
      expect((await dao.merchantById(first.id))!.canonical, 'Synced Name');
      expect(await _count(db, 'categories'), cats);
      expect(
        (await db.select(db.categories).get()).any((c) => c.id == userCat),
        isTrue,
      );

      // Idempotent: the hash is recorded, a third load is a no-op.
      final third = await loader(_FileSource()).loadIfNeeded();
      expect(third.outcome, CatalogSeedOutcome.alreadyPresent);
    });

    test(
      'FU-256: a paused restore gate defers the upgrade, then it runs',
      () async {
        await CatalogDao(db)
            .setMeta(version: 1, appliedAt: t0, signatureKid: 'k');
        final gate = IngestionPauseGate();
        CatalogSeedLoader gated() => CatalogSeedLoader(
          db: db,
          source: _FileSource(),
          trustedKeys: bundledSeedKeys(),
          allowDevKeys: true,
          gate: gate,
        );
        await gate.pause();
        expect(
          (await gated().loadIfNeeded()).outcome,
          CatalogSeedOutcome.alreadyPresent,
        );
        expect(await _count(db, 'catalog_keywords'), 0);
        gate.resume();
        expect(
          (await gated().loadIfNeeded()).outcome,
          CatalogSeedOutcome.upgraded,
        );
        expect(await _count(db, 'catalog_keywords'), greaterThan(0));
      },
    );

    test('two loaders at once leave one consistent catalog', () async {
      final results = await Future.wait([
        loader(_FileSource()).loadIfNeeded(),
        loader(_FileSource()).loadIfNeeded(),
      ]);
      expect(
        results.where((r) => r.outcome == CatalogSeedOutcome.loaded).length,
        greaterThanOrEqualTo(1),
      );
      expect(await _count(db, 'categories'), 17);
      final merchants = await _count(db, 'catalog_merchants');
      expect(merchants, greaterThan(100));
      await db.customStatement(
        "INSERT INTO catalog_alias_fts (catalog_alias_fts, rank) VALUES ('integrity-check', 1)",
      );
    });

    test('T-374: an install without sys:fees gets it and its uncategorised fee '
        'rows move once; user-categorised rows stay', () async {
      final map =
          jsonDecode(utf8.decode(_bundledJson())) as Map<String, Object?>;
      map['ops'] = [
        for (final o in (map['ops'] as List).cast<Map<String, Object?>>())
          if (o['code'] != 'fees' && o['category'] != 'fees') o,
      ];
      final old = _signed(Uint8List.fromList(utf8.encode(jsonEncode(map))));
      await loader(old).loadIfNeeded();
      expect(await CategoriesDao(db).bySystemCode('fees'), isNull);

      await db.customStatement(
        'INSERT INTO accounts (id, kind, label, default_currency, '
        "created_at, updated_at) VALUES ('a', 'debit', 'A', 'EGP', 1, 1)",
      );
      Future<void> txn(
        String id,
        String dir,
        String? key,
        String src,
        String? cat,
      ) => db.customStatement(
        'INSERT INTO transactions (id, account_id, source, direction, '
        'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
        'category_id, category_source, dedupe_key, created_at, updated_at) '
        "VALUES (?, 'a', 'manual', ?, 100, 'EGP', 1, 0, ?, ?, ?, 1, 1)",
        [id, dir, cat, src, key],
      );
      await txn('fee1', 'fee', null, 'none', null);
      await txn('fee2', 'expense', 'fxfee|p1', 'none', null);
      await txn('mine', 'fee', null, 'user', 'sys:bills');
      await txn('plain', 'expense', null, 'none', null);

      await loader(_FileSource()).loadIfNeeded();
      Future<String?> cat(String id) async =>
          (await db
                  .customSelect(
                    'SELECT category_id AS c FROM transactions WHERE id = ?',
                    variables: [Variable.withString(id)],
                  )
                  .getSingle())
              .read<String?>('c');
      expect(await CategoriesDao(db).bySystemCode('fees'), isNotNull);
      expect(await cat('fee1'), 'sys:fees');
      expect(await cat('fee2'), 'sys:fees');
      expect(await cat('mine'), 'sys:bills');
      expect(await cat('plain'), isNull);

      // Once: a fee row added later is left alone by the next start.
      await txn('fee3', 'fee', null, 'none', null);
      await loader(_FileSource()).loadIfNeeded();
      expect(await cat('fee3'), isNull);
    });
  });

  group('tampered or foreign seed is rejected before any write', () {
    test('one flipped byte in the JSON', () async {
      final json = _bundledJson();
      final sig = File('assets/catalog/catalog_seed.json.sig')
          .readAsStringSync();
      json[json.length ~/ 2] ^= 0x01;
      final source = _FileSource(
        gz: Uint8List.fromList(gzip.encode(json)),
        sig: sig,
      );
      expect(
        await _codeOf(() => loader(source).loadIfNeeded()),
        CatalogSeedException.badSignature,
      );
      await _expectEmptyCatalog(db);
    });

    test(
      'a valid-looking edit: a merchant moved to another category',
      () async {
        final text = utf8
            .decode(_bundledJson())
            .replaceFirst('"category":"groceries"', '"category":"income"');
        final source = _FileSource(
          gz: Uint8List.fromList(gzip.encode(utf8.encode(text))),
        );
        expect(
          await _codeOf(() => loader(source).loadIfNeeded()),
          CatalogSeedException.badSignature,
        );
        await _expectEmptyCatalog(db);
      },
    );

    test('a release-mode loader rejects the dev-signed seed', () async {
      expect(
        await _codeOf(
          () => loader(_FileSource(), allowDevKeys: false).loadIfNeeded(),
        ),
        CatalogSeedException.badSignature,
      );
      await _expectEmptyCatalog(db);
    });

    test('a changed, missing or foreign signature', () async {
      for (final sig in [
        '',
        'kid=s0000a; alg=ES256; sig=${'A' * 86}',
        File('assets/catalog/catalog_seed.json.sig')
            .readAsStringSync()
            .replaceFirst('s0000a', 's0002b'),
      ]) {
        expect(
          await _codeOf(() => loader(_FileSource(sig: sig)).loadIfNeeded()),
          CatalogSeedException.badSignature,
        );
      }
      await _expectEmptyCatalog(db);
    });

    test('an empty trusted-key set trusts nothing', () async {
      expect(
        await _codeOf(() => loader(_FileSource(), keys: []).loadIfNeeded()),
        CatalogSeedException.badSignature,
      );
      await _expectEmptyCatalog(db);
    });

    test(
      'correctly signed but not a valid seed (dangling reference)',
      () async {
        final json = Uint8List.fromList(
          utf8.encode(
            '{"version":1,"ops":[{"t":"merchant","op":"upsert","id":1,'
            '"canonical":"X","nameAr":"س","category":"groceries"}]}',
          ),
        );
        expect(
          await _codeOf(() => loader(_signed(json)).loadIfNeeded()),
          CatalogSeedException.danglingRef,
        );
        await _expectEmptyCatalog(db);
      },
    );

    test('corrupt gzip', () async {
      final source = _FileSource(gz: Uint8List.fromList([1, 2, 3, 4, 5]));
      expect(
        await _codeOf(() => loader(source).loadIfNeeded()),
        CatalogSeedException.notJson,
      );
      final truncated = gzip.encode(_bundledJson());
      final cut = _FileSource(
        gz: Uint8List.fromList(truncated.sublist(0, truncated.length ~/ 2)),
      );
      // A cut stream may inflate to a prefix: then the signature fails.
      expect(
        await _codeOf(() => loader(cut).loadIfNeeded()),
        anyOf(CatalogSeedException.notJson, CatalogSeedException.badSignature),
      );
      await _expectEmptyCatalog(db);
    });

    test('a gzip bomb stops at the cap', () async {
      final bomb = Uint8List.fromList(
        gzip.encode(Uint8List(maxSeedJsonBytes + 1024)),
      );
      expect(bomb.length, lessThan(maxSeedJsonBytes));
      expect(
        await _codeOf(() => loader(_FileSource(gz: bomb)).loadIfNeeded()),
        CatalogSeedException.tooLarge,
      );
      await _expectEmptyCatalog(db);
    });
  });

  test('a failure while applying rolls everything back', () async {
    // A custom category already holds system code `income`, so the 14th
    // category upsert hits UNIQUE(system_code) after 13 rows were written:
    // all of them must go, and meta must stay empty.
    await db.customStatement(
      'INSERT INTO categories (id, system_code, name_ar, name_en, icon, '
      'color, bucket, is_custom, is_archived, sort) VALUES '
      "('01HZZZZZZZZZZZZZZZZZZZZZZZ', 'income', 'x', 'x', 'i', '#000000', "
      "'needs', 1, 0, 99)",
    );
    Object? error;
    try {
      await loader(_FileSource()).loadIfNeeded();
    } on Object catch (e) {
      error = e;
    }
    expect(error, isA<DbWriteException>());
    expect(error.toString(), isNot(contains('income')));
    expect(await _count(db, 'catalog_meta'), 0);
    expect(await _count(db, 'catalog_merchants'), 0);
    expect(await _count(db, 'catalog_aliases'), 0);
    expect(await _count(db, 'categories'), 1);
  });
}
