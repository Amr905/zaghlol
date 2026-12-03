// T-372 (D-100 1 + 4, FU-417): a card first seen through a foreign-only
// purchase takes its currency from evidence (other messages of the card),
// an assumed currency is corrected by later evidence (only while the user
// has not set it) and its rows re-stored; a posted estimate followed by the
// same sender's billed message becomes one row. Registry, senders,
// merchants and amounts are synthetic.

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/review_items_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/db/daos/transfers_dao.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_types.dart';
import 'package:zaghlol/features/transactions/application/transfer_pairing.dart';
import 'package:zaghlol/features/transactions/application/transfer_pairing_hook.dart';
import 'package:zaghlol/features/transactions/data/drift_transaction_repository.dart';
import 'package:zaghlol/features/transactions/domain/transaction.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart' show account, link, txn;
import '../support/ingest_harness.dart';

const String _manifest =
    '{"schema": 1, "registryVersion": 1, "institutions": ["zbank"]}';

const String _shared = r'''
{
  "schema": 1,
  "drop": {"global": []},
  "last4": [],
  "shortcutKeywords": [],
  "generic": {"senderHints": [], "bodyHints": [], "alwaysCapture": []},
  "merchantCleaning": {"cityPhrases": []}
}
''';

String _t(
  String id,
  String event,
  String pattern, {
  String direction = 'expense',
  String channel = 'sms',
}) =>
    '{"id": "zbank.$id", "version": 1, "lang": "en", "channel": ["$channel"], '
    '"event": "$event", "direction": "$direction", "baseConfidence": 0.95, '
    '"pattern": "$pattern", "currencyMap": {"usd": "USD", "egp": "EGP"}}';

const String _amt = r'(?<amount>[\\d,.]+)';
const String _oamt = r'(?<oamount>[\\d,.]+)';
const String _m = r' at (?<merchant>[a-z]+)';
const String _card = r' card \\*(?<last4>\\d{4})';
const String _billed = r' \\((?<cur>egp) (?<amount>[\\d,.]+)\\)';
const String _fee = r'(?: fee egp (?<fee>[\\d,.]+))?';
const String _ref = r'(?: ref [0-9]+)?';
const String _inRef = r'(?: ref (?<ref>[0-9]+))?';

final String _bank =
    '''
{
  "code": "zbank",
  "names": {"ar": "بنك زد التجريبي", "en": "Z Test Bank"},
  "country": "EG",
  "defaultCurrency": "EGP",
  "senders": [{"match": "exact", "value": "ZBANK"}],
  "packages": ["com.zbank.app"],
  "walletCardNames": [],
  "last4": [],
  "drop": [],
  "templates": [
    ${_t('egp.sms', 'card_purchase', '^zbank: purchase (?<cur>egp) $_amt$_m$_card\$')},
    ${_t('fxb.sms', 'card_purchase_fx', '^zbank: purchase (?<cur>usd) $_amt$_m$_card$_ref\$')},
    ${_t('fxa.sms', 'card_purchase_fx', '^zbank: purchase (?<ocur>usd) $_oamt$_m$_card$_billed$_fee$_ref\$')},
    ${_t('fxlim.sms', 'card_purchase_fx', '^zbank: purchase (?<cur>usd) $_amt$_m$_card limit (?<acur>usd|egp) (?<available>[\\\\d,.]+)\$')},
    ${_t('in.sms', 'transfer_in', '^zbank: received (?<cur>usd|egp) $_amt$_card$_inRef\$', direction: 'income')},
    ${_t('inb.sms', 'transfer_in', '^zbank: received (?<ocur>usd) $_oamt$_card$_billed$_inRef\$', direction: 'income')},
    ${_t('sal.sms', 'salary', '^zbank: salary (?<cur>usd|egp) $_amt$_card\$', direction: 'income')},
    ${_t('out.sms', 'transfer_out', '^zbank: sent (?<cur>usd|egp) $_amt$_card\$')},
    ${_t('bal.sms', 'balance_only', '^zbank: card \\\\*(?<last4>\\\\d{4}) balance (?<cur>usd|egp) (?<balance>[\\\\d,.]+)\$', direction: 'neutral')},
    ${_t('fxa.notif', 'card_purchase_fx', '^purchase (?<ocur>usd) $_oamt$_m$_billed$_fee$_ref\$', channel: 'notification')}
  ]
}
''';

Registry _registry() {
  final result = RegistryLoader.load(
    manifest: _manifest,
    shared: _shared,
    institutions: {'zbank.json': _bank},
  );
  if (result.registry == null || !result.ok) {
    throw StateError(
      'T372_TEST_REGISTRY ${[for (final i in result.issues) '${i.path}:${i.code}']}',
    );
  }
  return result.registry!;
}

const int _min = 60 * 1000;
const int _day = 24 * 60 * _min;

/// 1 USD = 50.00 EGP.
const int _r50 = 50000000000;

/// A stored account id as the app makes them (the review setting's codec
/// only accepts these).
const String _uuid = '0b0c0d0e-1111-4222-8333-944455556666';

void main() {
  final registry = _registry();
  late IngestWorld w;

  setUp(() async => w = await IngestWorld.open());
  tearDown(() => w.close());

  Future<void> rate(int rateE9) => w.db.customStatement(
    'INSERT OR REPLACE INTO fx_rates (base, quote, rate_e9, as_of) '
    "VALUES ('USD', 'EGP', $rateE9, ${w.clockMs})",
  );

  Future<IngestBatchResult> run(List<IncomingMessage> batch) =>
      w.useCase(registry: registry)(batch);

  Future<Map<String, Object?>> card(String last4) async => (await w.rows(
    'SELECT id, default_currency FROM accounts WHERE last4 = ?',
    [last4],
  )).single;

  Future<List<Map<String, Object?>>> rows([String where = '1 = 1']) => w.rows(
    'SELECT id, account_id, direction, status, amount_minor, currency, '
    'original_amount_minor, original_currency, amount_estimated, '
    'fx_rate_e9, fx_rate_source, category_id, note, is_user_verified, '
    'deleted_at FROM transactions WHERE $where ORDER BY occurred_at, id',
  );

  Future<List<Map<String, Object?>>> reviewsWith(String reason) async => [
    for (final r in await w.reviews())
      if ((jsonDecode(r['payload']! as String) as Map)['reason'] == reason) r,
  ];

  Future<Map<String, String>> assumed() async {
    final r = await w.rows('SELECT value FROM settings WHERE key = ?', [
      accountCurrencyAssumedKey,
    ]);
    return Settings.accountCurrencyAssumed.parse(
      r.isEmpty ? null : r.single['value'] as String?,
    );
  }

  group('D-100 (1): a new card\'s currency from evidence', () {
    test('USD-only first, then an EGP balance SMS of the card in the same '
        'run: an EGP card, the USD row an estimate, nothing assumed', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('b1', 'ZBANK: Card *5555 balance EGP 9,000.00', rx: t0 + _min),
      ]);
      final c = await card('5555');
      expect(c['default_currency'], 'EGP');
      final t = (await rows("direction = 'expense'")).single;
      expect(t['account_id'], c['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 155000);
      expect(t['original_amount_minor'], 3100);
      expect(t['amount_estimated'], 1);
      expect(await assumed(), isEmpty);
    });

    test('a credit card whose limit is in EGP is an EGP card (limit in the '
        'run\'s other message)', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms(
          'l1',
          'ZBANK: Purchase USD 5.00 at apple card *5555 limit EGP 50,000.00',
          rx: t0 + _min,
        ),
      ]);
      expect((await card('5555'))['default_currency'], 'EGP');
      for (final t in await rows()) {
        expect(t['currency'], 'EGP');
        expect(t['amount_estimated'], 1);
      }
      expect(await assumed(), isEmpty);
    });

    test('USD-only purchase with a USD-limit message of the card: a USD '
        'card, nothing converted', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms(
          'l1',
          'ZBANK: Purchase USD 5.00 at apple card *5555 limit USD 2,000.00',
          rx: t0 + _min,
        ),
      ]);
      expect((await card('5555'))['default_currency'], 'USD');
      for (final t in await rows()) {
        expect(t['currency'], 'USD');
        expect(t['original_amount_minor'], isNull);
        expect(t['amount_estimated'], 0);
      }
    });

    test('limit evidence beats amount evidence', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('i1', 'ZBANK: Received USD 500.00 card *5555', rx: t0 + _min),
        sms('b1', 'ZBANK: Card *5555 balance EGP 9,000.00', rx: t0 + 2 * _min),
      ]);
      expect((await card('5555'))['default_currency'], 'EGP');
    });

    test('another card\'s balance is no evidence; no evidence: the bank\'s '
        'home currency, recorded as assumed', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('b1', 'ZBANK: Card *9999 balance USD 100.00', rx: t0 + _min),
      ]);
      final c = await card('5555');
      expect(c['default_currency'], 'EGP');
      expect(await assumed(), {c['id']: 'EGP'});
    });
  });

  group('D-100 (1): correct an assumed currency later', () {
    test('assumed USD (a USD transfer in the run), then a later EGP balance: '
        'the card becomes EGP and its USD purchase a converted estimate, '
        'in one go, with an audit', () async {
      await rate(_r50);
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('i1', 'ZBANK: Received USD 500.00 card *5555', rx: t0 + _min),
      ]);
      final c = await card('5555');
      expect(c['default_currency'], 'USD');
      expect(await assumed(), {c['id']: 'USD'});
      final before = (await rows("direction = 'expense'")).single;
      expect(before['currency'], 'USD');

      final result = await run([
        sms('b1', 'ZBANK: Card *5555 balance EGP 9,000.00', rx: t0 + _day),
      ]);
      expect((await card('5555'))['default_currency'], 'EGP');
      expect(await assumed(), isEmpty);
      final t = (await rows("direction = 'expense'")).single;
      expect(t['id'], before['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 155000);
      expect(t['original_amount_minor'], 3100);
      expect(t['original_currency'], 'USD');
      expect(t['amount_estimated'], 1);
      expect(t['fx_rate_source'], 'daily');
      expect(result.changedTxnIds, contains(t['id']));
      expect(result.changedAccountIds, contains(c['id']));
      // T-375: the USD transfer-in is re-stored too (its own audit).
      final audit = (await reviewsWith(ReviewReason.fxRestored))
          .singleWhere((r) => r['txn_id'] == t['id']);
      expect(audit['resolved_at'], isNotNull);
      expect(
        (jsonDecode(audit['payload']! as String) as Map)['previousAmount'],
        {'minor': 3100, 'currency': 'USD'},
      );
      final corrected = (await reviewsWith(
        ReviewReason.accountCurrencyCorrected,
      )).single;
      final payload = jsonDecode(corrected['payload']! as String) as Map;
      expect(payload['from'], 'USD');
      expect(payload['to'], 'EGP');
    });

    test('assumed EGP (no evidence), then a USD-limit message: the card '
        'becomes USD and the estimate its USD amount again, exact', () async {
      await rate(_r50);
      await run([sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555')]);
      expect((await rows()).single['amount_estimated'], 1);
      await run([
        sms(
          'l1',
          'ZBANK: Purchase USD 5.00 at apple card *5555 limit USD 2,000.00',
          rx: t0 + _day,
        ),
      ]);
      expect((await card('5555'))['default_currency'], 'USD');
      final all = await rows();
      expect(all, hasLength(2));
      for (final t in all) {
        expect(t['currency'], 'USD');
        expect(t['original_amount_minor'], isNull);
        expect(t['amount_estimated'], 0);
        expect(t['fx_rate_source'], isNull);
      }
      expect(all.first['amount_minor'], 3100);
    });

    test('no rate when corrected: the row is kept in USD with an open '
        '«ما عرفناش السعر» item (never silent)', () async {
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('i1', 'ZBANK: Received USD 500.00 card *5555', rx: t0 + _min),
      ]);
      await run([
        sms('b1', 'ZBANK: Card *5555 balance EGP 9,000.00', rx: t0 + _day),
      ]);
      final t = (await rows("direction = 'expense'")).single;
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 3100);
      final item = (await reviewsWith(ReviewReason.fxRateMissing))
          .singleWhere((r) => r['txn_id'] == t['id']);
      expect(item['resolved_at'], isNull);
    });

    test('a currency the user set is never changed: reviewed (T-311), or a '
        'credit limit saved in the edit screen', () async {
      await rate(_r50);
      // Reviewed: an app-made id in the review-done setting.
      await AccountsDao(w.db).insert(
        account(
          _uuid,
          institution: zbankCode,
          last4: '4444',
          currency: 'USD',
        ).copyWith(label: const Value('Reviewed card')),
      );
      await w.db.customStatement(
        'INSERT INTO settings (key, value, updated_at) VALUES '
        "('$accountCurrencyAssumedKey', '$_uuid=USD', 0), "
        "('account_review_done', '$_uuid', 0)",
      );
      // Credit limit: created assumed, then the user typed a limit.
      await run([sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555')]);
      final c5 = await card('5555');
      await w.db.customStatement(
        "UPDATE accounts SET kind = 'credit', credit_limit_minor = 5000000 "
        'WHERE id = ?',
        [c5['id']],
      );
      await run([
        sms('b4', 'ZBANK: Card *4444 balance EGP 9,000.00', rx: t0 + _day),
        sms(
          'l5',
          'ZBANK: Purchase USD 5.00 at apple card *5555 limit USD 2,000.00',
          rx: t0 + _day,
        ),
      ]);
      expect((await card('4444'))['default_currency'], 'USD');
      expect((await card('5555'))['default_currency'], 'EGP');
      expect(await reviewsWith(ReviewReason.accountCurrencyCorrected), isEmpty);
      // The flag is dropped: the user owns these currencies.
      expect(await assumed(), isEmpty);
    });

    test('a card the user made (never assumed) is never changed', () async {
      await AccountsDao(w.db)
          .insert(account('mine', institution: zbankCode, last4: '1234'));
      await run([sms('b1', 'ZBANK: Card *1234 balance USD 100.00')]);
      expect((await card('1234'))['default_currency'], 'EGP');
    });
  });

  group('D-101 (2), T-375: income, transfer legs and FU-457 on a '
      'correction', () {
    /// A card assumed USD (a USD purchase and a USD transfer-in in the
    /// run); returns its id.
    Future<String> assumedUsd() async {
      await run([
        sms('n1', 'ZBANK: Purchase USD 31.00 at netflix card *5555'),
        sms('i1', 'ZBANK: Received USD 500.00 card *5555', rx: t0 + _min),
      ]);
      final c = await card('5555');
      expect(await assumed(), {c['id']: 'USD'});
      return c['id']! as String;
    }

    Future<void> correctToEgp() => run([
      sms('b1', 'ZBANK: Card *5555 balance EGP 9,000.00', rx: t0 + _day),
    ]);

    Future<Map<String, Object?>> row(String id) async =>
        (await rows("id = '$id'")).single;

    /// Two legs paired as [kind] (both internal, as pairing leaves them).
    Future<void> pair(String id, String out, String in_, String kind) async {
      await w.db.customStatement(
        'INSERT INTO transfer_pairs (id, out_txn_id, in_txn_id, kind, '
        'created_at) VALUES (?, ?, ?, ?, 1)',
        [id, out, in_, kind],
      );
      await w.db.customStatement(
        'UPDATE transactions SET transfer_pair_id = ?, is_internal = 1 '
        'WHERE id IN (?, ?)',
        [id, out, in_],
      );
    }

    Future<void> leg(
      String id,
      String accountId,
      String direction,
      int minor,
      String currency, {
      String source = 'sms',
    }) => w.db
        .into(w.db.transactions)
        .insert(
          txn(
            id,
            accountId: accountId,
            direction: direction,
            amountMinor: minor,
            currency: currency,
            occurredAt: t0 + 2 * _min,
          ).copyWith(source: Value(source)),
        );

    Future<String?> pairKind(String id) async {
      final r = await w.rows('SELECT kind FROM transfer_pairs WHERE id = ?', [
        id,
      ]);
      return r.isEmpty ? null : r.single['kind'] as String?;
    }

    test('USD income on a card assumed USD, corrected to EGP: an EGP '
        'estimate (≈) with its USD original, audited', () async {
      await rate(_r50);
      await assumedUsd();
      final before = (await rows("direction <> 'expense'")).single;
      expect(before['currency'], 'USD');
      await correctToEgp();
      final t = await row(before['id']! as String);
      expect(t['direction'], before['direction']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 2500000);
      expect(t['original_amount_minor'], 50000);
      expect(t['original_currency'], 'USD');
      expect(t['amount_estimated'], 1);
      expect(t['fx_rate_source'], 'daily');
      expect(t['fx_rate_e9'], _r50);
      final audit = (await reviewsWith(ReviewReason.fxRestored))
          .singleWhere((r) => r['txn_id'] == t['id']);
      expect(audit['resolved_at'], isNotNull);
      expect(
        (jsonDecode(audit['payload']! as String) as Map)['previousAmount'],
        {'minor': 50000, 'currency': 'USD'},
      );
    });

    test('no rate: the USD income is kept in USD with an open '
        '«ما عرفناش السعر» item', () async {
      await assumedUsd();
      await correctToEgp();
      final t = (await rows("direction <> 'expense'")).single;
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 50000);
      expect(t['amount_estimated'], 0);
      final item = (await reviewsWith(ReviewReason.fxRateMissing))
          .singleWhere((r) => r['txn_id'] == t['id']);
      expect(item['resolved_at'], isNull);
    });

    test('a USD transfer leg on the card is converted and stays paired as a '
        'cross-currency transfer; negative: the other leg on the USD '
        'account keeps its currency and amount; no row lost', () async {
      await rate(_r50);
      final cardId = await assumedUsd();
      await AccountsDao(w.db).insert(
        account('usd', institution: 'BNK', last4: '7777', currency: 'USD'),
      );
      await leg('out1', 'usd', 'transfer_out', 10000, 'USD');
      await leg('in1', cardId, 'transfer_in', 10000, 'USD');
      await pair('p1', 'out1', 'in1', 'auto');
      final count = await w.count('transactions');

      await correctToEgp();
      final inLeg = await row('in1');
      expect(inLeg['currency'], 'EGP');
      expect(inLeg['amount_minor'], 500000);
      expect(inLeg['original_amount_minor'], 10000);
      expect(inLeg['amount_estimated'], 1);
      final out = await row('out1');
      expect(out['currency'], 'USD');
      expect(out['amount_minor'], 10000);
      expect(out['original_amount_minor'], isNull);
      expect(out['amount_estimated'], 0);
      expect(await pairKind('p1'), 'cross_currency');
      final linked = await w.rows(
        'SELECT transfer_pair_id, is_internal FROM transactions '
        "WHERE id IN ('in1', 'out1')",
      );
      for (final r in linked) {
        expect(r['transfer_pair_id'], 'p1');
        expect(r['is_internal'], 1);
      }
      expect(await w.count('transactions'), count);
      final audit = (await reviewsWith(ReviewReason.fxRestored))
          .singleWhere((r) => r['txn_id'] == 'in1');
      expect(
        (jsonDecode(audit['payload']! as String) as Map)['previousPairKind'],
        'auto',
      );
    });

    test('a cross-currency pair whose card leg becomes EGP like its other '
        'leg turns into an ordinary (manual) transfer, still linked', () async {
      await rate(_r50);
      final cardId = await assumedUsd();
      await AccountsDao(w.db)
          .insert(account('egpacc', institution: 'BNK', last4: '7777'));
      await leg('out2', cardId, 'transfer_out', 2000, 'USD');
      await leg('in2', 'egpacc', 'transfer_in', 99000, 'EGP');
      await pair('p2', 'out2', 'in2', 'cross_currency');
      await correctToEgp();
      expect((await row('out2'))['currency'], 'EGP');
      expect((await row('out2'))['amount_minor'], 100000);
      expect((await row('in2'))['amount_minor'], 99000);
      expect(await pairKind('p2'), 'manual');
    });

    test('an exchange inside the card (fx_conversion) is left as it is, with '
        'no item', () async {
      await rate(_r50);
      final cardId = await assumedUsd();
      await leg('xo', cardId, 'transfer_out', 1000, 'USD');
      await leg('xi', cardId, 'transfer_in', 50000, 'EGP');
      await pair('px', 'xo', 'xi', 'fx_conversion');
      await correctToEgp();
      expect((await row('xo'))['currency'], 'USD');
      expect((await row('xo'))['amount_minor'], 1000);
      expect(await pairKind('px'), 'fx_conversion');
      final items = [
        for (final r in await w.reviews())
          if (r['txn_id'] == 'xo' || r['txn_id'] == 'xi') r,
      ];
      expect(items, isEmpty);
    });

    test('FU-465: an exchange the user recorded between two accounts, its '
        'USD leg on the card, is kept with no rate item', () async {
      await rate(_r50);
      final cardId = await assumedUsd();
      await AccountsDao(w.db)
          .insert(account('egpacc', institution: 'BNK', last4: '7777'));
      await leg('uo', cardId, 'transfer_out', 1000, 'USD', source: 'manual');
      await leg('ui', 'egpacc', 'transfer_in', 50500, 'EGP', source: 'manual');
      await pair('pu', 'uo', 'ui', 'cross_currency');
      await correctToEgp();
      expect((await row('uo'))['currency'], 'USD');
      expect((await row('uo'))['amount_minor'], 1000);
      expect(await pairKind('pu'), 'cross_currency');
      expect([
        for (final r in await w.reviews())
          if (r['txn_id'] == 'uo' || r['txn_id'] == 'ui') r,
      ], isEmpty);
    });

    test('FU-457: a purchase the user only categorised is converted, its '
        'category and note kept', () async {
      await rate(_r50);
      await assumedUsd();
      await w.db.customStatement(
        'INSERT INTO categories (id, system_code, name_ar, name_en, icon, '
        "color, bucket, sort) VALUES ('c:fun', NULL, 'فسحة', 'Fun', "
        "'star', '#4D695C', 'wants', 30)",
      );
      await w.db.customStatement(
        "UPDATE transactions SET category_id = 'c:fun', "
        "category_source = 'user', note = 'tv', is_user_verified = 1 "
        "WHERE direction = 'expense'",
      );
      await correctToEgp();
      final t = (await rows("direction = 'expense'")).single;
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 155000);
      expect(t['original_amount_minor'], 3100);
      expect(t['amount_estimated'], 1);
      expect(t['category_id'], 'c:fun');
      expect(t['note'], 'tv');
      expect(t['is_user_verified'], 1);
      expect(
        (await reviewsWith(ReviewReason.fxRateMissing))
            .where((r) => r['txn_id'] == t['id']),
        isEmpty,
      );
    });

    test('a user-typed amount stays: a row the user entered, and a row '
        'whose rate source is the user; each gets an item', () async {
      await rate(_r50);
      final cardId = await assumedUsd();
      await leg('typed', cardId, 'expense', 4000, 'USD', source: 'manual');
      await w.db.customStatement(
        "UPDATE transactions SET fx_rate_source = 'user', "
        "is_user_verified = 1 WHERE direction = 'expense' AND source = 'sms'",
      );
      await correctToEgp();
      final asks = {
        for (final r in await reviewsWith(ReviewReason.fxRateMissing))
          r['txn_id'],
      };
      for (final t in await rows("direction = 'expense'")) {
        expect(t['currency'], 'USD');
        expect(t['amount_estimated'], 0);
        expect(asks, contains(t['id']));
      }
      expect((await row('typed'))['amount_minor'], 4000);
    });

    test('negative: a split purchase and an offset-linked income are not '
        'converted (kept with an item)', () async {
      await rate(_r50);
      await assumedUsd();
      final e = (await rows("direction = 'expense'")).single;
      final i = (await rows("direction <> 'expense'")).single;
      await w.db.customStatement(
        'INSERT INTO split_participants (id, expense_txn_id, name, '
        "share_minor, created_at) VALUES ('sp1', ?, 'Sara', 1000, 1)",
        [e['id']],
      );
      await w.db
          .into(w.db.offsetLinks)
          .insert(
            link(
              'ol1',
              expense: e['id']! as String,
              source: i['id']! as String,
              amountMinor: 500,
            ),
          );
      await correctToEgp();
      final asks = {
        for (final r in await reviewsWith(ReviewReason.fxRateMissing))
          r['txn_id'],
      };
      for (final id in [e['id'], i['id']]) {
        final t = await row(id! as String);
        expect(t['currency'], 'USD');
        expect(t['amount_estimated'], 0);
        expect(t['original_amount_minor'], isNull);
        expect(asks, contains(id));
      }
    });

    test('a deleted income is never touched', () async {
      await rate(_r50);
      await assumedUsd();
      await w.db.customStatement(
        "UPDATE transactions SET deleted_at = 1 WHERE direction <> 'expense'",
      );
      await correctToEgp();
      final t = (await rows("direction <> 'expense'")).single;
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 50000);
      expect(t['deleted_at'], 1);
    });
  });

  group('D-100 (4), FU-417: a posted estimate + the billed SMS', () {
    Future<Map<String, Object?>> estimate() async {
      await rate(_r50);
      await w.db.customStatement(
        'INSERT INTO categories (id, system_code, name_ar, name_en, icon, '
        "color, bucket, sort) VALUES ('c:fun', NULL, 'فسحة', 'Fun', "
        "'star', '#4D695C', 'wants', 30)",
      );
      await AccountsDao(w.db)
          .insert(account('egp', institution: zbankCode, last4: '1234'));
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      final e = (await rows()).single;
      expect(e['amount_estimated'], 1);
      return e;
    }

    const billed =
        'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,560.00) '
        'fee EGP 46.50';

    test(
      'estimate (category set by the user) + billed SMS a day later: one '
      'row with the bank\'s amount, the category kept, one fee row',
      () async {
        final e = await estimate();
        await w.db.customStatement(
          "UPDATE transactions SET category_id = 'c:fun', "
          "category_source = 'user', note = 'trip', is_user_verified = 1",
        );
        await run([sms('a1', billed, rx: t0 + _day)]);
        final all = await rows();
        expect(all, hasLength(2));
        final t = all.firstWhere((r) => r['direction'] == 'expense');
        expect(t['id'], e['id']);
        expect(t['amount_minor'], 156000);
        expect(t['currency'], 'EGP');
        expect(t['amount_estimated'], 0);
        expect(t['fx_rate_source'], 'bank');
        expect(t['category_id'], 'c:fun');
        expect(t['note'], 'trip');
        final fee = all.firstWhere((r) => r['direction'] == 'fee');
        expect(fee['amount_minor'], 4650);
        expect(
          await reviewsWith(ReviewReason.fxEstimateConfirmed),
          hasLength(1),
        );
      },
    );

    test('a second copy of the billed SMS (same text, or its notification '
        'a minute later) adds nothing', () async {
      await estimate();
      await run([sms('a1', billed, rx: t0 + _day)]);
      await run([sms('a1b', billed, rx: t0 + _day)]);
      await run([
        notif(
          'a2',
          'Purchase USD 31.00 at shop (EGP 1,560.00) fee EGP 46.50',
          rx: t0 + _day + _min,
        ),
      ]);
      expect(await w.count('transactions', "direction = 'expense'"), 1);
      expect(await w.count('transactions', "direction = 'fee'"), 1);
      expect(
        (await rows("direction = 'expense'")).single['amount_minor'],
        156000,
      );
    });

    test('a kept no-rate row + the billed SMS: one row', () async {
      await AccountsDao(w.db)
          .insert(account('egp', institution: zbankCode, last4: '1234'));
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      final kept = (await rows()).single;
      expect(kept['currency'], 'USD');
      await run([
        sms(
          'a1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,550.00)',
          rx: t0 + _day,
        ),
      ]);
      final t = (await rows()).single;
      expect(t['id'], kept['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 155000);
      expect(t['original_amount_minor'], 3100);
      expect(t['fx_rate_source'], 'bank');
      expect(
        (await reviewsWith(ReviewReason.fxRateMissing)).single['resolution'],
        ReviewReason.fxRateMissingBankResolution,
      );
    });

    Future<void> split(String txnId, int share) => w.db.customStatement(
      'INSERT INTO split_participants (id, expense_txn_id, name, '
      "share_minor, created_at) VALUES ('sp1', ?, 'Sara', ?, 1)",
      [txnId, share],
    );

    test('negative: a kept USD row with a split + the billed SMS keeps its '
        'currency and amount and gets a settledAmountDiffers item', () async {
      await AccountsDao(w.db)
          .insert(account('egp', institution: zbankCode, last4: '1234'));
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      final kept = (await rows()).single;
      expect(kept['currency'], 'USD');
      await split(kept['id']! as String, 1000);
      await run([
        sms(
          'a1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,550.00)',
          rx: t0 + _day,
        ),
      ]);
      final t = (await rows()).single;
      expect(t['id'], kept['id']);
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 3100);
      expect(await reviewsWith('settledAmountDiffers'), hasLength(1));
    });

    test(
      'an estimate with a small split still takes the bank\'s amount',
      () async {
        final e = await estimate();
        await split(e['id']! as String, 50000);
        await run([sms('a1', billed, rx: t0 + _day)]);
        final t = (await rows("direction = 'expense'")).single;
        expect(t['id'], e['id']);
        expect(t['amount_minor'], 156000);
        expect(t['currency'], 'EGP');
        expect(await reviewsWith('settledAmountDiffers'), isEmpty);
      },
    );

    test('a deleted estimate takes the billed SMS without being changed or '
        'brought back', () async {
      final e = await estimate();
      await w.db.customStatement('UPDATE transactions SET deleted_at = 1');
      await run([sms('a1', billed, rx: t0 + _day)]);
      final all = await rows();
      expect(all, hasLength(1));
      expect(all.single['id'], e['id']);
      expect(all.single['deleted_at'], isNotNull);
      expect(all.single['amount_minor'], 155000);
    });

    test('negative: two different USD 31.00 purchases at the shop the same '
        'day are not merged with one billed SMS', () async {
      await rate(_r50);
      await AccountsDao(w.db)
          .insert(account('egp', institution: zbankCode, last4: '1234'));
      await run([
        sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234 ref 1'),
        sms(
          'b2',
          'ZBANK: Purchase USD 31.00 at shop card *1234 ref 2',
          rx: t0 + 3 * 3600 * 1000,
        ),
      ]);
      await run([sms('a1', billed, rx: t0 + _day)]);
      final all = await rows("direction = 'expense'");
      expect(all, hasLength(3));
      expect(all.where((t) => t['amount_estimated'] == 1), hasLength(2));
      expect(await reviewsWith('possibleDuplicate'), hasLength(1));
    });

    test('negative: another card\'s billed SMS does not merge', () async {
      final e = await estimate();
      await AccountsDao(w.db)
          .insert(account('egp2', institution: zbankCode, last4: '9999'));
      await run([
        sms(
          'a1',
          'ZBANK: Purchase USD 31.00 at shop card *9999 (EGP 1,560.00)',
          rx: t0 + _day,
        ),
      ]);
      final all = await rows();
      expect(all, hasLength(2));
      final est = all.firstWhere((t) => t['id'] == e['id']);
      expect(est['amount_estimated'], 1);
      expect(est['amount_minor'], 155000);
      expect(all.firstWhere((t) => t['id'] != e['id'])['account_id'], 'egp2');
    });

    test('a billed SMS more than 7 days after the estimate is a new '
        'purchase', () async {
      await estimate();
      await run([sms('a1', billed, rx: t0 + 8 * _day)]);
      expect(await w.count('transactions', "direction = 'expense'"), 2);
    });
  });

  group('D-101 (2), T-376 (FU-464): income and transfers converted at '
      'ingest', () {
    /// An EGP card (debit) of the bank, known before the message.
    Future<void> egpCard() =>
        AccountsDao(w.db)
            .insert(account('egp', institution: zbankCode, last4: '1234'));

    Future<Map<String, Object?>> only(String direction) async =>
        (await rows("direction = '$direction'")).single;

    test('USD income (transfer in and salary) on an EGP card: EGP '
        'estimates (≈) with their USD originals', () async {
      await rate(_r50);
      await egpCard();
      await run([
        sms('i1', 'ZBANK: Received USD 500.00 card *1234'),
        sms('s1', 'ZBANK: Salary USD 1,000.00 card *1234', rx: t0 + _min),
      ]);
      for (final (direction, usd) in [
        ('transfer_in', 50000),
        ('income', 100000),
      ]) {
        final t = await only(direction);
        expect(t['account_id'], 'egp');
        expect(t['currency'], 'EGP');
        expect(t['amount_minor'], usd * 50);
        expect(t['original_amount_minor'], usd);
        expect(t['original_currency'], 'USD');
        expect(t['amount_estimated'], 1);
        expect(t['fx_rate_source'], 'daily');
        expect(t['fx_rate_e9'], _r50);
      }
      expect(await reviewsWith(ReviewReason.fxRateMissing), isEmpty);
    });

    test('a credited message that states the EGP amount is stored exact '
        '(bank amount, implied rate), no daily rate needed', () async {
      await egpCard();
      await run([
        sms('i1', 'ZBANK: Received USD 500.00 card *1234 (EGP 25,100.00)'),
      ]);
      final t = await only('transfer_in');
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 2510000);
      expect(t['original_amount_minor'], 50000);
      expect(t['original_currency'], 'USD');
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
      expect(t['fx_rate_e9'], 50200000000);
    });

    test('no rate: the USD income is kept in USD with an open '
        '«ما عرفناش السعر» item', () async {
      await egpCard();
      await run([sms('i1', 'ZBANK: Received USD 500.00 card *1234')]);
      final t = await only('transfer_in');
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 50000);
      expect(t['amount_estimated'], 0);
      expect(t['original_amount_minor'], isNull);
      final item = (await reviewsWith(ReviewReason.fxRateMissing)).single;
      expect(item['txn_id'], t['id']);
      expect(item['resolved_at'], isNull);
      expect(
        (jsonDecode(item['payload']! as String) as Map)['currency'],
        'EGP',
      );
    });

    test('a USD income estimate + its credited message a day later: one '
        'row with the bank\'s amount (FU-417 merge)', () async {
      await rate(_r50);
      await egpCard();
      await run([sms('s1', 'ZBANK: Salary USD 1,000.00 card *1234')]);
      final e = await only('income');
      expect(e['amount_estimated'], 1);
      await run([
        sms(
          'a1',
          'ZBANK: Received USD 1,000.00 card *1234 (EGP 50,300.00)',
          rx: t0 + _day,
        ),
      ]);
      // A transfer_in credited message never merges into an income row
      // (direction must match): its own exact row.
      expect(await w.count('transactions'), 2);
      expect((await only('income'))['amount_estimated'], 1);

      await run([sms('i1', 'ZBANK: Received USD 500.00 card *1234')]);
      final est = (await rows(
        "direction = 'transfer_in' AND original_amount_minor = 50000",
      )).single;
      expect(est['amount_estimated'], 1);
      await run([
        sms(
          'a2',
          'ZBANK: Received USD 500.00 card *1234 (EGP 25,150.00)',
          rx: t0 + _day + _min,
        ),
      ]);
      final all = await rows("direction = 'transfer_in'");
      expect(all, hasLength(2));
      final t = all.firstWhere((r) => r['id'] == est['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 2515000);
      expect(t['original_amount_minor'], 50000);
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
      expect(
        (await reviewsWith(ReviewReason.fxEstimateConfirmed)).single['txn_id'],
        est['id'],
      );
    });

    test('a USD transfer-out leg on the EGP card is converted; with the USD '
        'leg on the user\'s USD account it is a cross-currency pair, the '
        'other leg unchanged', () async {
      await rate(_r50);
      await egpCard();
      await AccountsDao(w.db).insert(
        account('usd', institution: 'BNK', last4: '7777', currency: 'USD'),
      );
      await w.db
          .into(w.db.transactions)
          .insert(
            txn(
              'in1',
              accountId: 'usd',
              direction: 'transfer_in',
              amountMinor: 10000,
              currency: 'USD',
              occurredAt: t0,
            ),
          );
      final pairing = TransferPairingUseCase(
        w.db,
        loadSchedule: () async => PaydaySchedule.single(1),
        clock: () => DateTime.fromMillisecondsSinceEpoch(w.clockMs),
      );
      await w.useCase(
        registry: registry,
        hooks: [TransferPairingHook(pairing)],
      )([sms('o1', 'ZBANK: Sent USD 100.00 card *1234')]);
      final out = await only('transfer_out');
      expect(out['currency'], 'EGP');
      expect(out['amount_minor'], 500000);
      expect(out['original_amount_minor'], 10000);
      expect(out['amount_estimated'], 1);
      // Two currencies: offered, never paired silently.
      final offer = (await w.reviews()).singleWhere(
        (r) => r['kind'] == ReviewKind.fxPairSuggestion,
      );
      expect(offer['txn_id'], out['id']);
      expect(offer['payload'], contains('in1'));

      final r = await pairing.link(out['id']! as String, 'in1');
      expect(r.pairKind, TransferPairKind.crossCurrency);
      final inLeg = (await rows("id = 'in1'")).single;
      expect(inLeg['currency'], 'USD');
      expect(inLeg['amount_minor'], 10000);
      expect(inLeg['original_amount_minor'], isNull);
    });

    test('a USD income into a USD account is unchanged', () async {
      await rate(_r50);
      await AccountsDao(w.db).insert(
        account('usd', institution: zbankCode, last4: '2222', currency: 'USD'),
      );
      await run([sms('i1', 'ZBANK: Received USD 500.00 card *2222')]);
      final t = await only('transfer_in');
      expect(t['account_id'], 'usd');
      expect(t['currency'], 'USD');
      expect(t['amount_minor'], 50000);
      expect(t['original_amount_minor'], isNull);
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], isNull);
      expect(await w.reviews(), isEmpty);
    });

    test('negative: an EGP income on a USD card is the bank\'s own amount, '
        'not converted (home-currency rule)', () async {
      await rate(_r50);
      await AccountsDao(w.db).insert(
        account('usd', institution: zbankCode, last4: '2222', currency: 'USD'),
      );
      await run([sms('i1', 'ZBANK: Received EGP 5,000.00 card *2222')]);
      final t = await only('transfer_in');
      expect(t['account_id'], 'usd');
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 500000);
      expect(t['original_amount_minor'], isNull);
      expect(t['amount_estimated'], 0);
      expect(await reviewsWith(ReviewReason.fxRateMissing), isEmpty);
    });

    test('negative: a USD income the user entered on the EGP card is never '
        'converted, also when the card\'s messages are', () async {
      await rate(_r50);
      await egpCard();
      final manual = await DriftTransactionRepository(TransactionsDao(w.db))
          .add(
            NewTransaction(
              accountId: 'egp',
              direction: TxnDirection.income,
              amount: Money(Currency.of('USD'), 70000),
              occurredAt: DateTime.fromMillisecondsSinceEpoch(t0, isUtc: true),
              occurredTzOffsetMin: 120,
            ),
          );
      await run([sms('s1', 'ZBANK: Salary USD 1,000.00 card *1234')]);
      final m = (await rows("id = '${manual.id}'")).single;
      expect(m['currency'], 'USD');
      expect(m['amount_minor'], 70000);
      expect(m['original_amount_minor'], isNull);
      expect(m['amount_estimated'], 0);
      expect(
        (await reviewsWith(ReviewReason.fxRateMissing))
            .where((r) => r['txn_id'] == manual.id),
        isEmpty,
      );
      final sms1 = (await rows("direction = 'income' AND source = 'sms'"))
          .single;
      expect(sms1['currency'], 'EGP');
      expect(sms1['amount_estimated'], 1);
    });
  });

  group('T-377 (FU-468, FU-470, FU-471)', () {
    Future<void> egpCard() =>
        AccountsDao(w.db)
            .insert(account('egp', institution: zbankCode, last4: '1234'));

    Future<void> usdAccount() => AccountsDao(w.db).insert(
      account('usd', institution: 'BNK', last4: '7777', currency: 'USD'),
    );

    /// A USD leg read from the other bank's SMS on the user's USD account.
    Future<void> usdLeg(String id, String direction, int minor) => w.db
        .into(w.db.transactions)
        .insert(
          txn(
            id,
            accountId: 'usd',
            direction: direction,
            amountMinor: minor,
            currency: 'USD',
            occurredAt: t0,
          ).copyWith(source: const Value('sms')),
        );

    TransferPairingUseCase pairingUseCase() => TransferPairingUseCase(
      w.db,
      loadSchedule: () async => PaydaySchedule.single(1),
      clock: () => DateTime.fromMillisecondsSinceEpoch(w.clockMs),
    );

    Future<IngestBatchResult> runPaired(
      TransferPairingUseCase pairing,
      List<IncomingMessage> batch,
    ) => w.useCase(registry: registry, hooks: [TransferPairingHook(pairing)])(
      batch,
    );

    Future<Map<String, Object?>> pairOf(String txnId) async => (await w.rows(
      'SELECT p.id, p.kind, p.out_txn_id, p.in_txn_id FROM transfer_pairs p '
      'WHERE p.out_txn_id = ? OR p.in_txn_id = ?',
      [txnId, txnId],
    )).single;

    Future<List<Map<String, Object?>>> openItems() async => [
      for (final r in await w.reviews())
        if (r['resolved_at'] == null) r,
    ];

    test('FU-468: a converted leg whose USD original exactly equals the '
        'other SMS leg\'s amount pairs as cross_currency, no suggestion '
        '(either order)', () async {
      await rate(_r50);
      await egpCard();
      await usdAccount();
      // Order 1: the USD leg is there first.
      await usdLeg('in1', 'transfer_in', 10000);
      final pairing = pairingUseCase();
      await runPaired(pairing, [
        sms('o1', 'ZBANK: Sent USD 100.00 card *1234'),
      ]);
      final out = (await rows("direction = 'transfer_out'")).single;
      expect(out['currency'], 'EGP');
      expect(out['amount_minor'], 500000);
      expect(out['original_amount_minor'], 10000);
      final p = await pairOf(out['id']! as String);
      expect(p['kind'], TransferPairKind.crossCurrency);
      expect(p['in_txn_id'], 'in1');
      expect(
        (await w.reviews()).where(
          (r) => r['kind'] == ReviewKind.fxPairSuggestion,
        ),
        isEmpty,
      );
      // Amounts untouched, both legs internal.
      final legs = {
        for (final r in await w.rows(
          'SELECT id, amount_minor, currency, is_internal FROM transactions',
        ))
          r['id']: (r['amount_minor'], r['currency'], r['is_internal']),
      };
      expect(legs, {'in1': (10000, 'USD', 1), out['id']: (500000, 'EGP', 1)});

      // Order 2: the converted leg is there first, the USD leg arrives.
      await runPaired(pairing, [
        sms('o2', 'ZBANK: Sent USD 40.00 card *1234', rx: t0 + 60 * _min),
      ]);
      final out2 = (await rows(
        "direction = 'transfer_out' AND original_amount_minor = 4000",
      )).single;
      await w.db
          .into(w.db.transactions)
          .insert(
            txn(
              'in2',
              accountId: 'usd',
              direction: 'transfer_in',
              amountMinor: 4000,
              currency: 'USD',
              occurredAt: t0 + 61 * _min,
            ).copyWith(source: const Value('sms')),
          );
      final r = await pairing.onPersisted('in2');
      expect(r.status, PairingStatus.paired);
      expect(r.pairKind, TransferPairKind.crossCurrency);
      expect((await pairOf('in2'))['out_txn_id'], out2['id']);
    });

    test('FU-468 negative: off by one minor unit is a suggestion only, '
        'nothing paired', () async {
      await rate(_r50);
      await egpCard();
      await usdAccount();
      await usdLeg('in1', 'transfer_in', 10001);
      await runPaired(pairingUseCase(), [
        sms('o1', 'ZBANK: Sent USD 100.00 card *1234'),
      ]);
      final out = (await rows("direction = 'transfer_out'")).single;
      expect(
        await w.rows(
          'SELECT id FROM transactions WHERE transfer_pair_id IS NOT NULL',
        ),
        isEmpty,
      );
      final offer = (await w.reviews()).singleWhere(
        (r) => r['kind'] == ReviewKind.fxPairSuggestion,
      );
      expect(offer['txn_id'], out['id']);
      expect(offer['payload'], contains('in1'));
    });

    test('FU-470: a credited message whose reference differs from the '
        'estimate\'s is not merged into it; the same reference is', () async {
      await rate(_r50);
      await egpCard();
      await run([sms('i1', 'ZBANK: Received USD 500.00 card *1234 ref 111')]);
      final est = (await rows("direction = 'transfer_in'")).single;
      expect(est['amount_estimated'], 1);
      await run([
        sms(
          'a1',
          'ZBANK: Received USD 500.00 card *1234 (EGP 25,150.00) ref 222',
          rx: t0 + _day,
        ),
      ]);
      final two = await rows("direction = 'transfer_in'");
      expect(two, hasLength(2));
      expect(
        two.firstWhere((r) => r['id'] == est['id'])['amount_estimated'],
        1,
      );
      expect(await reviewsWith(ReviewReason.fxEstimateConfirmed), isEmpty);

      await run([
        sms(
          'a2',
          'ZBANK: Received USD 500.00 card *1234 (EGP 25,100.00) ref 111',
          rx: t0 + _day + _min,
        ),
      ]);
      final after = await rows("direction = 'transfer_in'");
      expect(after, hasLength(2));
      final t = after.firstWhere((r) => r['id'] == est['id']);
      expect(t['amount_minor'], 2510000);
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
    });

    test('FU-471: an unpaired transfer leg kept in USD (no rate) is switched '
        'to the bank\'s EGP amount by a later credited message, with one '
        'item at most (answered)', () async {
      await egpCard();
      await run([sms('i1', 'ZBANK: Received USD 500.00 card *1234')]);
      final kept = (await rows("direction = 'transfer_in'")).single;
      expect(kept['currency'], 'USD');
      expect(await openItems(), hasLength(1));
      await run([
        sms(
          'a1',
          'ZBANK: Received USD 500.00 card *1234 (EGP 25,150.00)',
          rx: t0 + _day,
        ),
      ]);
      final t = (await rows("direction = 'transfer_in'")).single;
      expect(t['id'], kept['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 2515000);
      expect(t['original_amount_minor'], 50000);
      expect(t['original_currency'], 'USD');
      expect(t['fx_rate_source'], 'bank');
      expect(await reviewsWith('settledAmountDiffers'), isEmpty);
      expect(await openItems(), isEmpty);
      expect(
        (await reviewsWith(ReviewReason.fxRateMissing)).single['resolved_at'],
        isNotNull,
      );
    });

    test('FU-471: a kept leg in a same-currency pair is switched and its pair '
        're-kinded cross_currency; the other leg is unchanged, no second '
        'item', () async {
      await egpCard();
      await usdAccount();
      await usdLeg('out1', 'transfer_out', 50000);
      final pairing = pairingUseCase();
      await runPaired(pairing, [
        sms('i1', 'ZBANK: Received USD 500.00 card *1234'),
      ]);
      final kept = (await rows("direction = 'transfer_in'")).single;
      expect(kept['currency'], 'USD');
      expect((await pairOf('out1'))['kind'], TransferPairKind.auto);
      await runPaired(pairing, [
        sms(
          'a1',
          'ZBANK: Received USD 500.00 card *1234 (EGP 25,150.00)',
          rx: t0 + _day,
        ),
      ]);
      final t = (await rows("direction = 'transfer_in'")).single;
      expect(t['id'], kept['id']);
      expect(t['currency'], 'EGP');
      expect(t['amount_minor'], 2515000);
      final p = await pairOf('out1');
      expect(p['in_txn_id'], kept['id']);
      expect(p['kind'], TransferPairKind.crossCurrency);
      final other = (await rows("id = 'out1'")).single;
      expect(other['currency'], 'USD');
      expect(other['amount_minor'], 50000);
      expect(await reviewsWith('settledAmountDiffers'), isEmpty);
      expect(await openItems(), isEmpty);
    });
  });
}
