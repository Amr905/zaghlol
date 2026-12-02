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
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_types.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart' show account;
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
    ${_t('in.sms', 'transfer_in', '^zbank: received (?<cur>usd|egp) $_amt$_card\$', direction: 'income')},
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
      final audit = (await reviewsWith(ReviewReason.fxRestored)).single;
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
      final item = (await reviewsWith(ReviewReason.fxRateMissing)).single;
      expect(item['txn_id'], t['id']);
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
}
