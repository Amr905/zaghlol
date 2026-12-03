// T-378: the stored form of account ids in `account_review_done` and
// `account_currency_assumed`. Every id shape the app can create (or an older
// build created) must save and read back. All ids synthetic.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/settings/setting_key.dart';
import 'package:zaghlol/core/settings/settings_keys.dart';
import 'package:zaghlol/ingestion/ulid.dart';

/// Real-shaped ids: what the generators and `inst:$institution` produce, and
/// the shapes the PO's phone could hold.
final Map<String, String> shapes = {
  'uuid v4': '0a1b2c3d-1111-4222-8333-444455556666',
  'ulid (ingestion cards)': '01JE5XK2Q4N7ZB9Y3M8C6R1T0V',
  'ulid generated': UlidGenerator().next(),
  'inst short': 'inst:nbe',
  'inst sender code': 'inst:CIB-EG',
  'inst 33 char package': 'inst:com.example.bank.mobilebankin',
  'inst 64 char package':
      'inst:com.example.egypt.retailbanking.mobile.app.notifications.v2',
  'inst arabic sender': 'inst:البنك الأهلي المصري',
  'inst arabic long':
      'inst:بنك إتش إس بي سي مصر للخدمات المصرفية الإلكترونية والبطاقات',
  'comma': 'inst:a,b',
  'percent': 'inst:100%',
  'equals': 'inst:c=b',
  'literal %2C': 'inst:x%2Cy',
  'literal %25': 'inst:x%25y',
  'mixed escapes': 'inst:%2C,%25=%3D|~',
  'emoji': 'inst:🏦💳',
  'emoji 40 runes': 'inst:${'💰' * 40}',
  'lone surrogate': 'inst:\uD83Dx',
  'spaces and newline': 'inst: a \n b ',
  'v2 prefix lookalike': 'v2|x',
  'tilde start': '~abc',
};

void main() {
  final done = Settings.accountReviewDone;
  final assumed = Settings.accountCurrencyAssumed;

  group('account_review_done: every shape round-trips', () {
    for (final e in shapes.entries) {
      test(e.key, () {
        final text = done.format({e.value});
        expect(text, startsWith(AccountIdCodec.prefix));
        expect(done.parse(text), {e.value});
        expect(text.contains(','), isFalse, reason: 'one entry, no separator');
      });
    }
  });

  test('11 mixed ids save and read back (the PO flow size)', () {
    final ids = shapes.values.take(11).toSet();
    expect(ids, hasLength(11));
    final text = done.format(ids);
    expect(done.parse(text), ids);
    // Stable: the same set always stores the same text.
    expect(done.format(ids.toList().reversed.toSet()), text);
  });

  test('every shape at once saves and reads back', () {
    final ids = shapes.values.toSet();
    expect(done.parse(done.format(ids)), ids);
  });

  test('ULID set grows one step at a time over 11 steps', () {
    final gen = UlidGenerator();
    var stored = done.format(const <String>{});
    expect(stored, '');
    final expected = <String>{};
    for (var i = 0; i < 11; i++) {
      final id = gen.next();
      expected.add(id);
      stored = done.format({...done.parse(stored), id});
      expect(done.parse(stored), expected, reason: 'step ${i + 1}');
    }
  });

  group('old stored values (T-311/T-312) still read', () {
    test('uuid + inst list', () {
      expect(done.parse('0a1b2c3d-1111-4222-8333-444455556666,inst:cib'), {
        '0a1b2c3d-1111-4222-8333-444455556666',
        'inst:cib',
      });
    });
    test('escaped comma and percent', () {
      expect(done.parse('inst:100%25,inst:a%2Cb'), {'inst:100%', 'inst:a,b'});
    });
    test('the next write of an old value is v2', () {
      final old = done.parse('inst:cib');
      final next = done.format({...old, '01JE5XK2Q4N7ZB9Y3M8C6R1T0V'});
      expect(next, startsWith(AccountIdCodec.prefix));
      expect(done.parse(next), {'inst:cib', '01JE5XK2Q4N7ZB9Y3M8C6R1T0V'});
    });
  });

  group('refusals and corrupt text', () {
    test('an empty id is refused', () {
      expect(() => done.format({''}), throwsA(isA<SettingsException>()));
    });
    test('a set over the size cap is refused, not truncated', () {
      final big = {
        for (var i = 0; i < 600; i++) 'inst:${'x' * 20}${'$i'.padLeft(4, '0')}',
      };
      expect(() => done.format(big), throwsA(isA<SettingsException>()));
    });
    test('300 ULIDs fit (far more than a phone holds)', () {
      final gen = UlidGenerator();
      final ids = {for (var i = 0; i < 300; i++) gen.next()};
      expect(done.format(ids).length, lessThan(AccountIdCodec.maxChars));
    });
    test('corrupt v2 reads as the default', () {
      expect(done.parse('v2|!!!'), isEmpty);
      expect(done.parse('v2|a,'), isEmpty);
      expect(done.parse('v2|~YQ'), isEmpty, reason: 'odd UTF-16 bytes');
      expect(done.parse('v2|/w'), isEmpty, reason: 'invalid UTF-8');
    });
    test('v2 with no entries reads as empty', () {
      expect(done.parse('v2|'), isEmpty);
    });
  });

  group('account_currency_assumed: same encoding', () {
    for (final e in shapes.entries) {
      test(e.key, () {
        final text = assumed.format({e.value: 'USD'});
        expect(text, startsWith(AccountIdCodec.prefix));
        expect(assumed.parse(text), {e.value: 'USD'});
      });
    }
    test('mixed map round-trips', () {
      final m = {for (final id in shapes.values) id: 'EGP'};
      expect(assumed.parse(assumed.format(m)), m);
    });
    test('old T-372 values still read', () {
      expect(
        assumed.parse(
          '0a1b2c3d-1111-4222-8333-444455556666=USD,inst:c%3Db=EGP',
        ),
        {'0a1b2c3d-1111-4222-8333-444455556666': 'USD', 'inst:c=b': 'EGP'},
      );
    });
    test('a bad currency code reads as empty', () {
      final id = AccountIdCodec.encodeId('inst:nbe');
      expect(assumed.parse('v2|$id=usd'), isEmpty);
    });
    test('fits: count and size caps', () {
      expect(AccountCurrencyAssumedCodec.fits({'inst:nbe': 'EGP'}), isTrue);
      final many = {for (var i = 0; i < 301; i++) 'inst:$i': 'EGP'};
      expect(AccountCurrencyAssumedCodec.fits(many), isFalse);
      final huge = {for (var i = 0; i < 250; i++) 'inst:${'💰' * 30}$i': 'EGP'};
      expect(AccountCurrencyAssumedCodec.fits(huge), isFalse);
    });
  });

  test('entries are base64url, so no separator can leak in', () {
    for (final id in shapes.values) {
      final entry = AccountIdCodec.encodeId(id);
      expect(entry, matches(RegExp(r'^~?[A-Za-z0-9_-]+$')), reason: id);
      expect(AccountIdCodec.decodeId(entry), id);
    }
    expect(
      AccountIdCodec.encodeId('inst:nbe'),
      base64Url.encode(utf8.encode('inst:nbe')).replaceAll('=', ''),
    );
  });
}
