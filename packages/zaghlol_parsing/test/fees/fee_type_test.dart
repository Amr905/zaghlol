import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../support/registry_files.dart';

// T-385: fee type classifier, registry keys and included-fee support.
// Synthetic wording only.
const String _registryDir = '../../app/assets/registry';
const String _fixturesDir = '../../app/test/fixtures/sms';

ParsingPipeline _pipeline() {
  final institutions = <String, String>{};
  for (final f in Directory('$_registryDir/institutions').listSync()) {
    if (f is File) institutions[f.uri.pathSegments.last] = f.readAsStringSync();
  }
  final load = RegistryLoader.load(
    manifest: File('$_registryDir/registry_manifest.json').readAsStringSync(),
    shared: File('$_registryDir/shared.json').readAsStringSync(),
    institutions: institutions,
  );
  if (load.issues.isNotEmpty) {
    throw StateError('registry failed to load');
  }
  return ParsingPipeline(load.registry!);
}

ParseResult _run(
  ParsingPipeline p,
  String source,
  String body, [
  RegistryChannel channel = RegistryChannel.sms,
]) => p.parse(
  ParseRequest(
    body: body,
    source: source,
    channel: channel,
    receivedAt: DateTime.utc(2026, 10, 23, 11, 14),
  ),
);

Set<RegistryIssueCode> _codes(LintReport r) =>
    r.issues.map((i) => i.code).toSet();

LintReport _lint(RegistryFiles f) => lintRegistry(
  manifest: f.manifest,
  shared: f.shared,
  institutions: f.institutions,
  fixtures: f.fixtures,
);

void main() {
  group('feeTypeOf order', () {
    test('template field wins over event and keywords', () {
      expect(
        feeTypeOf(FeeType.wallet, 'ATM fee', TemplateEvent.atmWithdrawal),
        FeeType.wallet,
      );
    });

    test('parent event wins over keywords', () {
      expect(
        feeTypeOf(null, 'late fee', TemplateEvent.cardPurchaseFx),
        FeeType.fx,
      );
      // T-434: an ATM fee is "another bank" only when the text says so.
      expect(feeTypeOf(null, '', TemplateEvent.atmWithdrawal), FeeType.other);
      expect(
        feeTypeOf(null, 'at another bank atm', TemplateEvent.atmWithdrawal),
        FeeType.atm,
      );
      expect(feeTypeOf(null, '', TemplateEvent.instapayOut), FeeType.transfer);
      expect(feeTypeOf(null, '', TemplateEvent.transferOut), FeeType.transfer);
      // FU-485: a top-up is not a wallet cash-out; no parent mapping.
      expect(feeTypeOf(null, '', TemplateEvent.walletTopup), FeeType.other);
    });

    final cases = <(String, FeeType)>[
      // T-434: no other-bank cue: not "ATM at another bank".
      ('ATM fee EGP 12.00', FeeType.other),
      ('رسوم سحب 12.00 جم', FeeType.other),
      ('ATM fee EGP 12.00 at another bank', FeeType.atm),
      ('ATM fee EGP 12.00 other bank ATM', FeeType.atm),
      ('رسوم سحب 12.00 جم من ماكينة بنك آخر', FeeType.atm),
      ('رسوم سحب من ماكينة بنك تاني', FeeType.atm),
      ('Transfer fee EGP 5.00', FeeType.transfer),
      ('InstaPay fee EGP 5.00', FeeType.transfer),
      ('رسوم تحويل 5.00', FeeType.transfer),
      ('Annual card fee', FeeType.card),
      ('مصاريف سنوية', FeeType.card),
      ('مصاريف إدارية', FeeType.card),
      ('Admin fee', FeeType.card),
      ('رسوم كشف حساب', FeeType.card),
      ('Late payment fee', FeeType.late),
      ('غرامة تأخير', FeeType.late),
      ('Cash out fee', FeeType.wallet),
      ('رسوم المحفظة', FeeType.wallet),
      ('Service charge', FeeType.other),
      ('عمولة خدمة', FeeType.other),
      ('', FeeType.other),
    ];
    for (final (text, type) in cases) {
      test('keywords: "$text" is ${type.wire}', () {
        expect(feeTypeOf(null, text, null), type);
      });
    }

    test('a Latin keyword is a whole word (calculated is not late)', () {
      expect(feeTypeOf(null, 'calculated charge', null), FeeType.other);
    });

    test('T-434: a template feeType atm without the cue is other', () {
      expect(feeTypeOf(FeeType.atm, 'atm fee egp 12', null), FeeType.other);
      expect(
        feeTypeOf(FeeType.atm, 'atm fee egp 12 another bank', null),
        FeeType.atm,
      );
    });

    test('wire names round-trip, unknown is null', () {
      for (final t in FeeType.values) {
        expect(FeeType.fromWire(t.wire), t);
      }
      expect(FeeType.fromWire('nope'), isNull);
      expect(FeeType.fromWire(null), isNull);
    });
  });

  group('keyword fallback skips the merchant (FU-486)', () {
    final nbe = _pipeline().registry.byCode('nbe')!;
    // nbe.fee_other.en has no feeType; the groups are given by hand so the
    // merchant text can carry a fee keyword.
    final t = nbe.templates.firstWhere((x) => x.id == 'nbe.fee_other.en');
    ExtractedFields feeWith(String body, Map<String, String> extra) =>
        extractFields(
          nbe,
          t,
          {'cur': 'egp', 'amount': '12.00', ...extra},
          DateTime.utc(2026, 10, 23, 11, 14),
          foldedBody: foldBody(body),
        );

    test('a merchant named like a keyword gives no type', () {
      final r = feeWith('Service charge EGP 12.00 at ATM Cafe', {
        'merchant': 'ATM Cafe',
      });
      expect(r.feeType, FeeType.other);
    });

    test('the same words outside the merchant still type the fee', () {
      final r = feeWith('Service charge EGP 12.00 ATM cash other bank', {});
      expect(r.feeType, FeeType.atm);
    });

    test('a counterparty with a keyword is skipped too', () {
      final r = feeWith('Service charge EGP 12.00 to Late Night', {
        'counterparty': 'Late Night',
      });
      expect(r.feeType, FeeType.other);
    });
  });

  group('registry lint', () {
    final base = RegistryFiles.load();
    void edit(RegistryFiles f, void Function(Map<String, Object?> t) e) =>
        f.editInstitution('nbe.json', (j) {
          e((j['templates']! as List<Object?>).first! as Map<String, Object?>);
        });

    test('unknown feeType is badValue', () {
      final f = base.copy();
      edit(f, (t) {
        t['feeType'] = 'bogus';
      });
      expect(_codes(_lint(f)), contains(RegistryIssueCode.badValue));
    });

    test(
      'feeType on a template with no fee and not a fee event is rejected',
      () {
        final f = base.copy();
        edit(f, (t) {
          t['feeType'] = 'atm';
        });
        expect(_codes(_lint(f)), contains(RegistryIssueCode.badValue));
      },
    );

    test('feeIncluded without a fee group is missingGroup', () {
      final f = base.copy();
      edit(f, (t) {
        t['feeIncluded'] = true;
      });
      expect(_codes(_lint(f)), contains(RegistryIssueCode.missingGroup));
    });

    test('feeIncluded must be a boolean', () {
      final f = base.copy();
      edit(f, (t) {
        t['feeIncluded'] = 'yes';
      });
      expect(_lint(f).ok, isFalse);
    });
  });

  group('bundled registry through the pipeline', () {
    final p = _pipeline();

    test('fx fee: type from the parent event, not included', () {
      final r = _run(
        p,
        'NBE',
        'NBE: Purchase of USD 31.00 at SYNTHSTORE.COM with NBE Visa **4567 (EGP 1,550.00). FX fee EGP 46.50. Avl Bal EGP 5000.00',
      ) as ParseParsed;
      expect(r.fields.fee?.toCanonicalString(), '46.50');
      expect(r.fields.feeType, FeeType.fx);
      expect(r.fields.feeIncluded, isFalse);
    });

    test('included fee: parsed with the flag, amount stays the total', () {
      final r = _run(
        p,
        'NBE',
        'NBE: ATM withdrawal EGP 1,005.00 incl. fee EGP 5.00 with card **4567.',
      ) as ParseParsed;
      expect(r.fields.amount?.toCanonicalString(), '1005.00');
      expect(r.fields.fee?.toCanonicalString(), '5.00');
      // T-434: the message doesn't say another bank's machine.
      expect(r.fields.feeType, FeeType.other);
      expect(r.fields.feeIncluded, isTrue);
    });

    test('fee notice: the amount is the fee and has a type', () {
      final r = _run(
        p,
        'NBE',
        'NBE: Transfer fee EGP 5.00 charged to card **4567.',
      ) as ParseParsed;
      expect(r.event, TemplateEvent.fee);
      expect(r.fields.feeType, FeeType.transfer);
      expect(r.fields.fee, isNull);
      expect(r.fields.feeIncluded, isFalse);
    });

    test('a plain purchase has no fee type', () {
      final map = jsonDecode(
        File('$_fixturesDir/nbe/card_purchase_en_plain.json')
            .readAsStringSync(),
      ) as Map<String, Object?>;
      final r = _run(p, 'NBE', map['body']! as String);
      expect(r, isA<ParseParsed>());
      final f = (r as ParseParsed).fields;
      expect(f.feeType, isNull);
      expect(f.feeIncluded, isFalse);
    });

    test('the generic parser never reports an included fee', () {
      final bodies = [
        'ATM withdrawal EGP 1,005.00 incl. fee EGP 5.00 with card **4567.',
        'Purchase EGP 300.00 including fee EGP 10.00 at SYNTHSHOP card **4567',
        'تم سحب نقدي 1005.00 جم شامل رسوم 5.00 جم ببطاقة **4567',
        'Purchase of USD 31.00 at SYNTHSTORE.COM card **4567 (EGP 1,550.00). FX fee EGP 46.50',
      ];
      for (final b in bodies) {
        final r = _run(p, 'SOMEBANK', b, RegistryChannel.share);
        // ParseGeneric has no fee fields at all; a template match from an
        // unknown sender would be the only way to carry one.
        expect(r, isNot(isA<ParseParsed>()));
      }
    });

    test('an unknown sender never gets a template result (so no fee) for any fixture body', () {
      var generic = 0;
      for (final f in Directory(_fixturesDir).listSync(recursive: true)) {
        if (f is! File || !f.path.endsWith('.json')) continue;
        final map = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
        final body = map['body'];
        if (body is! String) continue;
        final r = _run(p, 'SOMEBANK', body, RegistryChannel.share);
        expect(r, isNot(isA<ParseParsed>()), reason: f.path);
        if (r is ParseGeneric) {
          generic++;
        }
      }
      expect(generic, greaterThan(0));
    });
  });

  group('fixture coverage per fee type', () {
    final byType = <String, Set<String>>{};
    final langs = <String, Set<String>>{};
    for (final f in Directory(_fixturesDir).listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.json')) continue;
      final map = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      final expectMap = (map['expect'] as Map<String, Object?>?) ?? const {};
      final type = expectMap['feeType'] as String?;
      if (type == null) continue;
      byType.putIfAbsent(type, () => {}).add(f.path);
      final tid = (expectMap['template'] as String?) ?? '';
      langs.putIfAbsent(type, () => {}).add(tid.split('.').last);
    }
    for (final t in FeeType.values) {
      test('${t.wire}: at least two fixtures, Arabic and English', () {
        expect(byType[t.wire]?.length ?? 0, greaterThanOrEqualTo(2));
        expect(langs[t.wire], containsAll(['ar', 'en']));
      });
    }
  });
}
