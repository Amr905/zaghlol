// T-309 (D-97): a purchase in another currency on a card in EGP is stored in
// EGP: the bank's amount when the message has it, else today's rate marked
// estimated (≈) until the bank confirms; the fee is its own row; a later
// copy with the bank's amount replaces the estimate once and never touches
// another purchase. Registry, senders, merchants and amounts are synthetic.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/review_items_dao.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart' show account;

import 'package:zaghlol/features/ingestion/domain/ingest_types.dart';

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

String _t(String id, String event, String pattern, {String channel = 'sms'}) =>
    '{"id": "zbank.$id", "version": 1, "lang": "en", "channel": ["$channel"], '
    '"event": "$event", "direction": "expense", "baseConfidence": 0.95, '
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
    ${_t('hold.sms', 'pending_auth', '^zbank: hold (?<cur>usd) $_amt$_m$_card\$')},
    ${_t('fxa.notif', 'card_purchase_fx', '^purchase (?<ocur>usd) $_oamt$_m$_billed$_fee$_ref\$', channel: 'notification')},
    ${_t('fxb.notif', 'card_purchase_fx', '^purchase (?<cur>usd) $_amt$_m$_ref\$', channel: 'notification')}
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
      'FX_TEST_REGISTRY ${[for (final i in result.issues) '${i.path}:${i.code}']}',
    );
  }
  return result.registry!;
}

const int _min = 60 * 1000;

/// 1 USD = 50.00 EGP.
const int _r50 = 50000000000;

void main() {
  final registry = _registry();
  late IngestWorld w;

  setUp(() async {
    w = await IngestWorld.open();
    // An EGP card and a USD card of the synthetic bank.
    await AccountsDao(w.db)
        .insert(account('egp', institution: zbankCode, last4: '1234'));
    await AccountsDao(w.db).insert(
      account('usd', institution: zbankCode, last4: '7777', currency: 'USD'),
    );
  });
  tearDown(() => w.close());

  Future<void> rate(int rateE9, {int? asOf}) => w.db.customStatement(
    'INSERT OR REPLACE INTO fx_rates (base, quote, rate_e9, as_of) '
    "VALUES ('USD', 'EGP', $rateE9, ${asOf ?? w.clockMs})",
  );

  Future<void> run(List<IncomingMessage> batch) =>
      w.useCase(registry: registry)(batch);

  Future<List<Map<String, Object?>>> rows() => w.rows(
    'SELECT id, account_id, direction, status, amount_minor, currency, '
    'original_amount_minor, original_currency, amount_estimated, '
    'fx_rate_e9, fx_rate_source, dedupe_key, category_id, is_user_verified '
    'FROM transactions ORDER BY occurred_at, id',
  );

  Future<List<Map<String, Object?>>> reviewsWith(String reason) async => [
    for (final r in await w.reviews())
      if ((jsonDecode(r['payload']! as String) as Map)['reason'] == reason) r,
  ];

  /// Negative proof 1: never a foreign amount on an EGP account without
  /// its conversion (unless flagged for review).
  Future<void> noSilentForeignOnEgp() async {
    final bad = await w.rows(
      'SELECT t.id FROM transactions t JOIN accounts a ON a.id = t.account_id '
      'WHERE t.currency <> a.default_currency AND NOT EXISTS (SELECT 1 FROM '
      'review_items r WHERE r.txn_id = t.id AND r.resolved_at IS NULL AND '
      "json_extract(r.payload, '\$.reason') = 'fxRateMissing')",
    );
    expect(bad, isEmpty);
  }

  group('ingest on an EGP card', () {
    test('(a) the bank states EGP 1,550.00 beside USD 31.00: stored exact, '
        'source bank, the implied rate 50.00', () async {
      await run([
        sms(
          'a1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,550.00)',
        ),
      ]);
      final t = (await rows()).single;
      expect(t, containsPair('account_id', 'egp'));
      expect(t['amount_minor'], 155000);
      expect(t['currency'], 'EGP');
      expect(t['original_amount_minor'], 3100);
      expect(t['original_currency'], 'USD');
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_e9'], _r50);
      expect(t['fx_rate_source'], 'bank');
      await noSilentForeignOnEgp();
    });

    test('(b) only USD 31.00: converted at today\'s rate, estimated, the '
        'USD kept as the original', () async {
      await rate(_r50);
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      final t = (await rows()).single;
      expect(t['account_id'], 'egp');
      expect(t['amount_minor'], 155000);
      expect(t['currency'], 'EGP');
      expect(t['original_amount_minor'], 3100);
      expect(t['original_currency'], 'USD');
      expect(t['amount_estimated'], 1);
      expect(t['fx_rate_e9'], _r50);
      expect(t['fx_rate_source'], 'daily');
      expect(await reviewsWith(ReviewReason.fxRateMissing), isEmpty);
      await noSilentForeignOnEgp();
    });

    test(
      '(b) the rate is stored as EGP → USD only: its inverse is used',
      () async {
        await w.db.customStatement(
          'INSERT INTO fx_rates (base, quote, rate_e9, as_of) '
          "VALUES ('EGP', 'USD', 20000000, ${w.clockMs})",
        );
        await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
        final t = (await rows()).single;
        expect(t['amount_minor'], 155000);
        expect(t['fx_rate_e9'], _r50);
      },
    );

    for (final (what, setUpRate) in [
      ('no rate stored', () async {}),
      (
        'only a rate older than 72 h',
        () => rate(_r50, asOf: t0 - 4 * 24 * 3600 * 1000),
      ),
    ]) {
      test('(b) with $what: kept in USD as the message says and an open '
          'review item asks for the EGP amount (never silent)', () async {
        await setUpRate();
        await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
        final t = (await rows()).single;
        expect(t['currency'], 'USD');
        expect(t['amount_minor'], 3100);
        expect(t['original_amount_minor'], isNull);
        expect(t['amount_estimated'], 0);
        final items = await reviewsWith(ReviewReason.fxRateMissing);
        expect(items, hasLength(1));
        expect(items.single['txn_id'], t['id']);
        expect(items.single['resolved_at'], isNull);
        await noSilentForeignOnEgp();
      });
    }
  });

  test('a USD purchase on a USD card is not converted', () async {
    await rate(_r50);
    await run([sms('u1', 'ZBANK: Purchase USD 31.00 at shop card *7777')]);
    final t = (await rows()).single;
    expect(t['account_id'], 'usd');
    expect(t['currency'], 'USD');
    expect(t['amount_minor'], 3100);
    expect(t['original_amount_minor'], isNull);
    expect(t['fx_rate_source'], isNull);
    expect(t['amount_estimated'], 0);
  });

  test('an EGP purchase is stored exactly as before (no FX fields)', () async {
    await rate(_r50);
    await run([sms('e1', 'ZBANK: Purchase EGP 120.00 at shop card *1234')]);
    final t = (await rows()).single;
    expect(t['amount_minor'], 12000);
    expect(t['fx_rate_source'], isNull);
    expect(t['fx_rate_e9'], isNull);
  });

  group('fee', () {
    test('a fee in the same message is its own fee row on the same card, '
        'linked to the purchase, never added into it', () async {
      await run([
        sms(
          'f1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,550.00) '
              'fee EGP 46.50',
        ),
      ]);
      final all = await rows();
      expect(all, hasLength(2));
      final purchase = all.firstWhere((t) => t['direction'] == 'expense');
      final fee = all.firstWhere((t) => t['direction'] == 'fee');
      expect(purchase['amount_minor'], 155000);
      expect(fee['amount_minor'], 4650);
      expect(fee['currency'], 'EGP');
      expect(fee['account_id'], 'egp');
      expect(fee['dedupe_key'], 'fxfee|${purchase['id']}');
      expect(fee['category_id'], isNull); // no `sys:fees` in this catalog
    });

    test('with the «رسوم» category in the catalog the fee row gets it, and '
        'a copy on another channel adds no second fee', () async {
      await w.db.customStatement(
        'INSERT INTO categories (id, system_code, name_ar, name_en, icon, '
        "color, bucket, sort) VALUES ('sys:fees', 'fees', 'رسوم', 'Fees', "
        "'receipt', '#4D695C', 'needs', 20)",
      );
      await run([
        sms(
          'f1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,550.00) '
              'fee EGP 46.50',
        ),
      ]);
      await run([
        notif(
          'f2',
          'Purchase USD 31.00 at shop (EGP 1,550.00) fee EGP 46.50',
          rx: t0 + _min,
        ),
      ]);
      final fees = [
        for (final t in await rows())
          if (t['direction'] == 'fee') t,
      ];
      expect(fees, hasLength(1));
      expect(fees.single['category_id'], 'sys:fees');
      expect(await w.count('transactions', "direction = 'expense'"), 1);
    });
  });

  group('reconcile', () {
    test('estimate → the bank\'s amount on the notification copy replaces it '
        'exactly once: flag cleared, source bank, implied rate, one audit '
        'item with the old estimate', () async {
      await rate(_r50);
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      final before = (await rows()).single;
      expect(before['amount_estimated'], 1);

      await run([
        notif('a1', 'Purchase USD 31.00 at shop (EGP 1,560.00)', rx: t0 + _min),
      ]);
      final t = (await rows()).single;
      expect(t['id'], before['id']);
      expect(t['amount_minor'], 156000);
      expect(t['currency'], 'EGP');
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
      // 1,560.00 / 31.00 = 50.322580645...
      expect(t['fx_rate_e9'], 50322580645);
      expect(t['original_amount_minor'], 3100);
      final audit = await reviewsWith(ReviewReason.fxEstimateConfirmed);
      expect(audit, hasLength(1));
      expect(audit.single['resolved_at'], isNotNull);
      expect(audit.single['txn_id'], t['id']);
      final payload = jsonDecode(audit.single['payload']! as String) as Map;
      expect(payload['estimatedAmount'], {'minor': 155000, 'currency': 'EGP'});
      expect(payload['rateE9'], _r50);
      expect(payload['rateSource'], 'daily');

      // A second notification with the same amounts a minute later is
      // another real purchase (that row already took a notification copy):
      // the confirmed row is never touched again.
      await run([
        notif(
          'a2',
          'Purchase USD 31.00 at shop (EGP 1,570.00) ref 2',
          rx: t0 + 2 * _min,
        ),
      ]);
      final all = await rows();
      expect(all, hasLength(2));
      expect(all.firstWhere((r) => r['id'] == t['id'])['amount_minor'], 156000);
      expect(await reviewsWith(ReviewReason.fxEstimateConfirmed), hasLength(1));
    });

    test('the bank-amount message first, then the USD-only copy on another '
        'channel: one row, still exact', () async {
      await rate(_r50);
      await run([
        sms(
          'a1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,560.00)',
        ),
      ]);
      await run([notif('b1', 'Purchase USD 31.00 at shop', rx: t0 + _min)]);
      final t = (await rows()).single;
      expect(t['amount_minor'], 156000);
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
    });

    test('pending USD hold (estimated) → the posted message with the bank '
        'amount: one row, posted, exact', () async {
      await rate(_r50);
      await run([sms('h1', 'ZBANK: Hold USD 31.00 at shop card *1234')]);
      expect((await rows()).single['status'], 'pending');
      await run([
        sms(
          'p1',
          'ZBANK: Purchase USD 31.00 at shop card *1234 (EGP 1,555.00)',
          rx: t0 + 3 * 3600 * 1000,
        ),
      ]);
      final t = (await rows()).single;
      expect(t['status'], 'posted');
      expect(t['amount_minor'], 155500);
      expect(t['amount_estimated'], 0);
      expect(t['fx_rate_source'], 'bank');
    });

    test('negative proof 3: two estimated purchases of the same USD amount '
        'at the same shop within the window are never merged: the bank '
        'amount goes to a new row with a possible-duplicate item, both '
        'estimates untouched', () async {
      await rate(_r50);
      await run([
        sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234 ref 1'),
        sms('b2', 'ZBANK: Purchase USD 31.00 at shop card *1234 ref 2'),
      ]);
      await run([
        notif('a1', 'Purchase USD 31.00 at shop (EGP 1,560.00)', rx: t0 + _min),
      ]);
      final all = await rows();
      expect(all, hasLength(3));
      final estimates = [
        for (final t in all)
          if (t['amount_estimated'] == 1) t,
      ];
      expect(estimates, hasLength(2));
      for (final e in estimates) {
        expect(e['amount_minor'], 155000);
        expect(e['fx_rate_source'], 'daily');
      }
      expect(await reviewsWith(ReviewReason.fxEstimateConfirmed), isEmpty);
      final dup = await reviewsWith('possibleDuplicate');
      expect(dup, hasLength(1));
      final ids =
          (jsonDecode(dup.single['payload']! as String)
                  as Map)['candidateTxnIds']
              as List;
      expect(ids.toSet(), {for (final e in estimates) e['id']});
    });

    test(
      'a purchase at another shop is never reconciled with the estimate',
      () async {
        await rate(_r50);
        await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
        await run([
          notif(
            'a1',
            'Purchase USD 31.00 at other (EGP 1,560.00)',
            rx: t0 + _min,
          ),
        ]);
        final all = await rows();
        expect(all, hasLength(2));
        expect(all.where((t) => t['amount_estimated'] == 1), hasLength(1));
      },
    );

    test('a user-verified estimate is never overwritten: the bank amount '
        'goes to a review item', () async {
      await rate(_r50);
      await run([sms('b1', 'ZBANK: Purchase USD 31.00 at shop card *1234')]);
      await w.db.customStatement(
        'UPDATE transactions SET is_user_verified = 1',
      );
      await run([
        notif('a1', 'Purchase USD 31.00 at shop (EGP 1,560.00)', rx: t0 + _min),
      ]);
      final t = (await rows()).single;
      expect(t['amount_minor'], 155000);
      expect(t['amount_estimated'], 1);
      expect(await reviewsWith('settledAmountDiffers'), hasLength(1));
    });
  });
}
