// T-110: the Ask Zaghlol grammar against the synthetic utterance set
// (test/fixtures/chat/ask_utterances.tsv, written by the T-110 builder, not
// real user questions). Table-driven: utterance -> intent + slots.

import 'dart:io';

import 'package:test/test.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

const entities = AskEntities(
  categories: [
    AskEntity('sys:dining', ['اكل', 'مطاعم', 'food', 'coffee', 'قهوة']),
    AskEntity('sys:groceries', ['سوبرماركت', 'groceries']),
    AskEntity('sys:transport', ['مواصلات', 'بنزين', 'fuel', 'transport']),
    AskEntity('sys:bills', ['فواتير', 'bills']),
  ],
  merchants: [
    AskEntity('carrefour', ['Carrefour', 'كارفور'], partial: true),
    AskEntity('uber', ['Uber', 'اوبر'], partial: true),
    AskEntity('talabat', ['Talabat', 'طلبات'], partial: true),
    AskEntity('amazon', ['Amazon', 'امازون'], partial: true),
  ],
  accounts: [
    AskEntity('a_cib_debit', ['CIB Debit'], partial: true),
    AskEntity('a_cib_credit', ['CIB Credit'], partial: true),
    AskEntity('a_misr', ['Banque Misr', 'بنك مصر'], partial: true),
    AskEntity('a_voda', ['فودافون كاش', 'Vodafone Cash'], partial: true),
  ],
);

String period(AskPeriod? p) {
  if (p == null) return '-';
  final k = p.kind.name;
  return switch (p.kind) {
    AskPeriodKind.lastDays => '$k:${p.count}',
    AskPeriodKind.monthOfYear =>
      p.year == null ? '$k:${p.month}' : '$k:${p.month}:${p.year}',
    AskPeriodKind.allTime => k,
    _ => '$k:${p.offset}',
  };
}

String ids(Set<String> s) => s.isEmpty ? '-' : (s.toList()..sort()).join(',');

void main() {
  final lines = File('test/fixtures/chat/ask_utterances.tsv')
      .readAsLinesSync()
      .where((l) => !l.startsWith('#') && l.isNotEmpty)
      .toList();

  test('the set has at least 300 utterances', () {
    expect(lines.length, greaterThanOrEqualTo(300));
  });

  test('every fixture row parses to its expected intent and slots', () {
    final failures = <String>[];
    for (var i = 0; i < lines.length; i++) {
      final c = lines[i].split('\t');
      final r = parseAskQuestion(c[0], entities: entities);
      final String got;
      final String want;
      if (c[1].startsWith('!')) {
        want = c[1];
        got = r is AskUnrecognized ? '!${r.reason.name}' : 'understood';
      } else {
        want = c.sublist(1).join('|');
        got = switch (r) {
          final AskUnderstood u =>
            '${u.intent.name}|${period(u.slots.period)}|'
                '${period(u.slots.compareWith)}|${u.slots.categoryId ?? '-'}|'
                '${ids(u.slots.merchantIds)}|${ids(u.slots.accountIds)}|'
                '${u.slots.currencyCode ?? '-'}|${u.slots.limit ?? '-'}|'
                '${u.slots.periodDefaulted ? 1 : 0}',
          final AskUnrecognized u => '!${u.reason.name}',
        };
      }
      if (got != want) failures.add('row ${i + 2}: want $want got $got');
    }
    // Row numbers only: the utterances are never printed.
    final pass = lines.length - failures.length;
    // ignore: avoid_print
    print('ask fixtures: $pass/${lines.length}');
    expect(failures, isEmpty, reason: failures.take(60).join('\n'));
  });

  group('never throws, never fabricates', () {
    test('blank and control input', () {
      for (final s in ['', '   ', '\n\t', '\u0000\u0001\u0002', '‏‎']) {
        expect(parseAskQuestion(s), isA<AskUnrecognized>());
      }
    });

    test('long and hostile input stays bounded', () {
      for (final s in [
        'ا' * 100000,
        'صرفت ' * 5000,
        '😀' * 400,
        '${'(a+)+' * 100}b',
        List.filled(200, 'x').join(' '),
        '\u0000' * 1000,
      ]) {
        final r = parseAskQuestion(s, entities: entities);
        expect(r, isA<AskUnrecognized>());
      }
    });

    test('long and hostile input stays under 1 s (benchmark)', () {
      final sw = Stopwatch()..start();
      for (final s in [
        'ا' * 100000,
        'صرفت ' * 5000,
        '😀' * 400,
        '${'(a+)+' * 100}b',
        List.filled(200, 'x').join(' '),
        '\u0000' * 1000,
      ]) {
        final r = parseAskQuestion(s, entities: entities);
        expect(r, isA<AskUnrecognized>());
      }
      expect(sw.elapsedMilliseconds, lessThan(1000));
    }, tags: 'benchmark');

    test('FU-157c: courtesy filler words do not make a balance question unknownTarget', () {
      for (final q in ['what is my balance, thanks', 'my balance pls']) {
        final r = parseAskQuestion(q, entities: entities);
        expect(r, isA<AskUnderstood>(), reason: q);
        expect((r as AskUnderstood).intent, AskIntent.accountBalance);
      }
    });

    test('word cap: cues after the cap are ignored', () {
      final q = '${List.filled(maxAskTokens, 'ايه').join(' ')} صرفت';
      expect(parseAskQuestion(q), isA<AskUnrecognized>());
    });

    test('an oversized entity list is capped, not trusted', () {
      final many = [
        for (var i = 0; i < maxAskEntities; i++) AskEntity('m$i', ['store$i']),
        const AskEntity('late', ['uniquename']),
      ];
      final r = parseAskQuestion(
        'صرفت كام على uniquename',
        entities: AskEntities(merchants: many),
      );
      expect(r, isA<AskUnrecognized>());
    });

    test('Arabic-Indic digits equal Western digits', () {
      AskSlots slots(String q) =>
          (parseAskQuestion(q, entities: entities) as AskUnderstood).slots;
      expect(
        slots('اخر ٣٠ يوم صرفت كام').period,
        slots('اخر 30 يوم صرفت كام').period,
      );
    });

    test('the result never prints the question or the names', () {
      final r = parseAskQuestion('صرفت كام على كارفور', entities: entities);
      expect(r.toString(), isNot(contains('كارفور')));
      expect(entities.merchants.first.toString(), isNot(contains('Carrefour')));
    });

    test('a question never yields a number: only intents and slots', () {
      // The parser has no amounts in its output type at all; an unknown
      // question is AskUnrecognized (FR-CHAT-03).
      expect(parseAskQuestion('كام سعر الدهب'), isA<AskUnrecognized>());
    });
  });

  test('budget: under 10 ms per question with a full entity list', () {
    final big = AskEntities(
      categories: entities.categories,
      merchants: [
        for (var i = 0; i < 500; i++)
          AskEntity('m$i', ['Merchant Number $i', 'متجر $i'], partial: true),
        ...entities.merchants,
      ],
      accounts: entities.accounts,
    );
    final texts = [for (final l in lines) l.split('\t').first];
    final sw = Stopwatch()..start();
    for (final t in texts) {
      parseAskQuestion(t, entities: big);
    }
    sw.stop();
    final perQuestionUs = sw.elapsedMicroseconds ~/ texts.length;
    // Loose bound for CI machines: the budget is 10 ms (10000 us).
    expect(perQuestionUs, lessThan(10000));
  }, tags: 'benchmark');

  test('chips list is the closed set the app maps to keys', () {
    expect(AskChip.values.length, 13);
  });

  group('T-398 goal left, fees paid, tightest day', () {
    const planEntities = AskEntities(
      categories: [
        AskEntity('sys:bills', ['فواتير', 'bills']),
        AskEntity('sys:housing', ['ايجار', 'rent', 'housing']),
      ],
      goals: [
        AskEntity('g_umrah', ['العمرة', 'Umrah'], partial: true),
        AskEntity('g_phone', ['موبايل جديد', 'New phone'], partial: true),
        AskEntity('g_wedding', ['الفرح', 'Wedding'], partial: true),
        AskEntity('g_gold', ['الدهب', 'Gold stash'], partial: true),
        AskEntity('g_rent', ['Rent'], partial: true),
      ],
    );
    final rows = File('test/fixtures/chat/ask_plan_ahead.tsv')
        .readAsLinesSync()
        .where((l) => !l.startsWith('#') && l.isNotEmpty)
        .toList();

    test('every row parses to its intent and slots', () {
      final failures = <String>[];
      for (var i = 0; i < rows.length; i++) {
        final c = rows[i].split('\t');
        final r = parseAskQuestion(c[0], entities: planEntities);
        final got = switch (r) {
          final AskUnderstood u =>
            '${u.intent.name}|${ids(u.slots.goalIds)}|'
                '${u.slots.goalNameUnmatched ? 1 : 0}|'
                '${period(u.slots.period)}|${u.slots.currencyCode ?? '-'}',
          final AskUnrecognized u => '!${u.reason.name}',
        };
        final want = c.sublist(1).join('|');
        if (got != want) failures.add('row ${i + 2}: want $want got $got');
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('at least 8 phrasings per intent in each language', () {
      for (final intent in ['goalLeft', 'feesPaid', 'tightestDay']) {
        for (final arabic in [true, false]) {
          final n = rows.where((r) {
            final c = r.split('\t');
            return c[1] == intent &&
                RegExp(r'[\u0600-\u06FF]').hasMatch(c[0]) == arabic;
          }).length;
          expect(n, greaterThanOrEqualTo(8), reason: '$intent ar=$arabic');
        }
      }
    });

    test(
      'Arabic-Indic digits and hamza / ta-marbuta variants are the same',
      () {
        AskIntent? of(String q) {
          final r = parseAskQuestion(q, entities: planEntities);
          return r is AskUnderstood ? r.intent : null;
        }

        expect(of('رسوم اخر ٣٠ يوم'), AskIntent.feesPaid);
        expect(of('رسوم اخر 30 يوم'), AskIntent.feesPaid);
        for (final q in ['أنهي يوم أضيق', 'انهي يوم اضيق', 'انهى يوم اضيق']) {
          expect(of(q), AskIntent.tightestDay, reason: q);
        }
        for (final q in [
          'فاضل كام على العمرة',
          'فاضل كام على العمره',
          'فاضل كام علي العمرة',
        ]) {
          expect(of(q), AskIntent.goalLeft, reason: q);
        }
        for (final q in ['رسوم', 'الرسوم', 'عمولة', 'عموله']) {
          expect(of('كام $q الشهر ده'), AskIntent.feesPaid, reason: q);
        }
      },
    );

    test('they do not steal phrases from the existing intents', () {
      const keep = {
        'how much is left in my budget': AskIntent.budgetRemaining,
        'فاضل كام في الميزانية': AskIntent.budgetRemaining,
        'what is left of my budget this month': AskIntent.budgetRemaining,
        'how much did I spend on rent': AskIntent.spend,
        'صرفت كام على الايجار': AskIntent.spend,
        'how much did I spend this month': AskIntent.spend,
        'دفعت كام الشهر ده': AskIntent.spend,
        'how much did I save this month': AskIntent.savings,
        'وفرت كام الشهر ده': AskIntent.savings,
        'what bills are due': AskIntent.upcomingDues,
        'اقساطي الجاية': AskIntent.upcomingDues,
        'what was my biggest expense': AskIntent.biggestExpense,
        'اكبر مصروف الشهر ده': AskIntent.biggestExpense,
        'my balance': AskIntent.accountBalance,
        'رصيدي كام': AskIntent.accountBalance,
        'top merchants this month': AskIntent.topMerchants,
        'roast me': AskIntent.roast,
        'compare this month with last month': AskIntent.comparePeriods,
        'غيرت كام دولار الشهر ده': AskIntent.exchange,
      };
      for (final e in keep.entries) {
        final r = parseAskQuestion(e.key, entities: planEntities);
        expect(r, isA<AskUnderstood>(), reason: e.key);
        expect((r as AskUnderstood).intent, e.value, reason: e.key);
      }
    });

    test('a goal name alone never makes a goal question', () {
      // A goal called "Rent" must not take "spent on rent" from the spend
      // intent, and a bare name is not a question.
      final r = parseAskQuestion(
        'how much did I spend on Rent',
        entities: planEntities,
      );
      expect((r as AskUnderstood).intent, AskIntent.spend);
      expect(
        parseAskQuestion('Umrah', entities: planEntities),
        isA<AskUnrecognized>(),
      );
      expect(
        parseAskQuestion('العمرة', entities: planEntities),
        isA<AskUnrecognized>(),
      );
    });

    test('goal questions with no goal list still parse and name no goal', () {
      final r = parseAskQuestion('فاضل كام على الاهداف بتاعتي');
      expect((r as AskUnderstood).intent, AskIntent.goalLeft);
      expect(r.slots.goalIds, isEmpty);
    });

    test('goal names and the question never appear in toString', () {
      final r = parseAskQuestion(
        'how much is left for Umrah',
        entities: planEntities,
      );
      expect(r.toString(), isNot(contains('Umrah')));
      expect(r.toString(), isNot(contains('g_umrah')));
    });
  });

  group('T-408 paceDrivers, monthEndLeft, topSpendDay', () {
    const e = AskEntities(
      categories: [
        AskEntity('sys:travel', ['سفر', 'Travel']),
        AskEntity('sys:dining', ['اكل', 'مطاعم']),
      ],
      merchants: [
        AskEntity('carrefour', ['Carrefour', 'كارفور'], partial: true),
      ],
      accounts: [
        AskEntity('a_cib', ['CIB'], partial: true),
      ],
      goals: [
        AskEntity('g_travel', ['سفر', 'Travel'], partial: true),
      ],
    );
    AskUnderstood? u(String q) {
      final r = parseAskQuestion(q, entities: e);
      return r is AskUnderstood ? r : null;
    }

    void expectIntent(Map<String, AskIntent> m) {
      for (final x in m.entries) {
        expect(u(x.key)?.intent, x.value, reason: x.key);
      }
    }

    test('regression phrases keep their intent', () {
      expectIntent({
        'معايا كام في حسابي؟': AskIntent.accountBalance,
        'رصيدي كام': AskIntent.accountBalance,
        'عندي كام في CIB': AskIntent.accountBalance,
        'how much do I have': AskIntent.accountBalance,
        'فاضل كام في الميزانية': AskIntent.budgetRemaining,
        'اقدر اصرف كام النهارده': AskIntent.budgetRemaining,
        'how much is left in my budget': AskIntent.budgetRemaining,
        'صرفت كام النهارده': AskIntent.spend,
        'صرفت كام امبارح': AskIntent.spend,
        'أكتر محل صرفت فيه': AskIntent.topMerchants,
        'top merchants this month': AskIntent.topMerchants,
        'إيه أكبر حاجة صرفتها': AskIntent.biggestExpense,
        'أضيق يوم': AskIntent.tightestDay,
        'إيه أصعب يوم جاي': AskIntent.tightestDay,
        'صرفت أكتر من الشهر اللي فات؟': AskIntent.comparePeriods,
        'فاضل كام للهدف': AskIntent.goalLeft,
      });
      expect(u('صرفت كام النهارده')!.slots.period!.kind, AskPeriodKind.day);
      expect(u('صرفت كام امبارح')!.slots.period!.offset, -1);
    });

    test('monthEndLeft', () {
      expectIntent({
        'هيفضل معايا كام آخر الشهر؟': AskIntent.monthEndLeft,
        'هيفضل معايا كام اخر الشهر': AskIntent.monthEndLeft,
        'سيتبقى معي كم في نهاية الشهر': AskIntent.monthEndLeft,
        'how much will i have at month end': AskIntent.monthEndLeft,
        'what will be left at the end of the month': AskIntent.monthEndLeft,
      });
    });

    test('weak monthEndLeft cues do not defeat the unknown-target guard', () {
      for (final q in [
        'معايا كام لحد القبض',
        'how much do i have until payday',
        'كام معايا لحد القبض',
      ]) {
        expect(parseAskQuestion(q), isA<AskUnrecognized>(), reason: q);
      }
      expectIntent({'هيفضل معايا كام آخر الشهر؟': AskIntent.monthEndLeft});
    });

    test('topSpendDay and its period', () {
      expectIntent({
        'إيه أكتر يوم صرفت فيه؟': AskIntent.topSpendDay,
        'ايه اكثر يوم صرفت فيه': AskIntent.topSpendDay,
        'ما هو اغلى يوم': AskIntent.topSpendDay,
        'what was my biggest day': AskIntent.topSpendDay,
        'which day did I spend the most': AskIntent.topSpendDay,
      });
      var r = u('which day did I spend the most last month')!;
      expect(r.intent, AskIntent.topSpendDay);
      expect(period(r.slots.period), 'month:-1');
      r = u('إيه أكتر يوم صرفت فيه في أكتوبر')!;
      expect(r.intent, AskIntent.topSpendDay);
      expect(r.slots.period!.kind, AskPeriodKind.monthOfYear);
      expect(r.slots.period!.month, 10);
      r = u('اكتر يوم صرفت فيه في ٢٠٢٥ اكتوبر')!;
      expect(r.intent, AskIntent.topSpendDay);
      // A day period from a cue word is dropped; default is the month.
      r = u('اليوم اللي صرفت فيه اكتر النهارده')!;
      expect(r.intent, AskIntent.topSpendDay);
      expect(r.slots.period!.kind, AskPeriodKind.month);
    });

    test('paceDrivers', () {
      expectIntent({
        'ليه ماشي أسرع الشهر ده؟': AskIntent.paceDrivers,
        'ماشي إزاي الشهر ده': AskIntent.paceDrivers,
        'why am I spending faster': AskIntent.paceDrivers,
        'what is my burn rate': AskIntent.paceDrivers,
        'ما هو معدل الصرف': AskIntent.paceDrivers,
        'ليه ماشي اسرع ٣ ايام': AskIntent.paceDrivers,
      });
      expect(u('ماشي إزاي الشهر ده')!.slots.period, isNull);
    });

    test('FU-529 m-2: least-spend day is neither tightest nor top', () {
      for (final q in [
        'اقل يوم صرفت فيه',
        'أقل يوم صرفت فيه',
        'lowest day I spent',
      ]) {
        final r = parseAskQuestion(q, entities: e);
        expect(r, isA<AskUnrecognized>(), reason: q);
      }
      expect(u('اقل يوم')?.intent, AskIntent.tightestDay);
      expect(u('lowest day')?.intent, AskIntent.tightestDay);
    });

    test('FU-529 m-3: goal and category with the same name', () {
      final a = u('فاضل كام لهدف السفر');
      expect(a?.intent, AskIntent.goalLeft);
      expect(a?.slots.goalIds, {'g_travel'});
      final b = u('فاضل كام للسفر');
      expect(b?.intent, isNot(AskIntent.goalLeft));
      expect(b?.slots.goalIds ?? const <String>{}, isEmpty);
      // FU-538: understood (never unrecognised, so never online), carrying
      // the category reading.
      expect(b?.intent, AskIntent.budgetRemaining);
      expect(b?.slots.categoryId, isNotNull);
      expect(
        u('how much is left for my travel goal')?.intent,
        AskIntent.goalLeft,
      );
      expect(
        u('how much is left for travel')?.intent,
        isNot(AskIntent.goalLeft),
      );
    });
  });
}
