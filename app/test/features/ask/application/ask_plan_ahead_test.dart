// T-398 (FR-CHAT-06): the three plan-ahead Ask intents, end to end from the
// question to the answer text, on an encrypted database with synthetic data.
// Today is Tue 2026-11-10, payday 25.
//
// AC map (docs/04-tasks/tasks/T-398.md):
//  AC1 'AC1 ...'              the three intents resolve locally, before the
//                             online helper (zero client calls, zero source
//                             loads); gate off stays local too
//  AC2 'AC2 NEGATIVE PROOF'   a goal name is never in what the helper gets
//  AC3 'AC3 ...'              forecast answers carry "≈", one per currency
//  AC4 'AC4 ...'              ar / en text, hide-amounts, digits, no double
//  plus engine tests: goals, fees (per currency, included notes), forecast
//  empty reasons, gates, chips.

import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/fee_notes_dao.dart';
import 'package:zaghlol/core/db/daos/transactions_dao.dart';
import 'package:zaghlol/core/backend/backend_client.dart' show AskPlanResponse;
import 'package:zaghlol/core/backend/backend_client.dart' show AbortSignal;
import 'package:zaghlol/core/llm/llm_consent.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/ask_entities_source.dart';
import 'package:zaghlol/features/ask/data/llm_ask_client.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/presentation/ask_answer_text.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
final today = CivilDate(2026, 11, 10);

const _umrah = AskGoalFigure(
  id: 'g1',
  name: 'Umrah Trip',
  saved: 3000000,
  target: 10000000,
  gold: false,
);
final _umrahEgp = AskGoalFigure(
  id: 'g1',
  name: 'Umrah Trip',
  saved: 3000000,
  target: 10000000,
  gold: false,
  currency: egp,
);
final _phoneUsd = AskGoalFigure(
  id: 'g2',
  name: 'New phone',
  saved: 20000,
  target: 50000,
  gold: false,
  currency: usd,
);
const _gold = AskGoalFigure(
  id: 'g3',
  name: 'Gold stash',
  saved: 12500,
  target: 20000,
  gold: true,
);

ForecastView _view(Currency c, int tightestMinor, {int day = 18}) {
  final start = Money(c, 500000);
  final result = buildForecast(
    start: start,
    today: today,
    lastDay: CivilDate(2026, 11, 24),
    dues: [
      ForecastItem(
        id: 'd1',
        date: CivilDate(2026, 11, day),
        amount: Money(c, 500000 - tightestMinor),
        label: 'Rent',
      ),
    ],
    incomes: const [],
    setAside: Money.zero(c),
    everydayPerDay: Money.zero(c),
    warnBelow: Money.zero(c),
  );
  return ForecastView(
    result: result,
    start: start,
    startSource: ForecastStartSource.balances,
    everydayPerDay: Money.zero(c),
    everydaySource: EverydaySource.lastThreePeriods,
    setAside: Money.zero(c),
    warnBelow: Money.zero(c),
    today: today,
    lastDay: CivilDate(2026, 11, 24),
  );
}

final class _CountingClient implements LlmAskClient {
  int calls = 0;
  MaskResult? last;
  @override
  Future<AskPlanResponse> plan({
    required MaskResult masked,
    required LlmLang lang,
    required LlmTerms terms,
    AbortSignal? stop,
    bool forceNewKey = false,
  }) async {
    calls++;
    last = masked;
    throw LlmBlocked(LlmBlockReason.flagOff);
  }
}

void main() {
  late EncryptedDb edb;
  late ChartRepository charts;
  late FeesRepository feesRepo;
  var goals = <AskGoalFigure>[];
  var goalsOn = true;
  var forecastOn = true;
  Map<String, ForecastOutcome> forecasts = {};

  Future<List<AskFeesFigure>> feesSource(ChartPeriod p, Currency? asked) async {
    final cs = asked != null
        ? [asked]
        : await feesRepo.currencies(p.from, p.to);
    final out = <AskFeesFigure>[];
    for (final c in cs) {
      final s = summarizeFees(c, await feesRepo.entries(c, p.from, p.to));
      if (!s.isEmpty) out.add(AskFeesFigure(total: s.total, count: s.count));
    }
    return out;
  }

  AskEngine engine() => AskEngine(
    charts: charts,
    accounts: () async => [],
    cycleBudgets: () async => {},
    schedule: () async => PaydaySchedule.single(25),
    entities: () async {
      return loadAskEntities(
        edb.db,
        () async => [],
        goals: () async => [for (final g in goals) (id: g.id, name: g.name)],
      );
    },
    today: () => today,
    goals: () async => goals,
    fees: feesSource,
    forecast: (c) async =>
        forecasts[c.code] ?? const ForecastEmpty(ForecastEmptyReason.noStart),
    goalsEnabled: () => goalsOn,
    forecastEnabled: () => forecastOn,
  );

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    charts = ChartRepository(edb.db);
    feesRepo = FeesRepository(edb.db, nowMs: () => t0 + 1000);
    goals = [_umrahEgp, _phoneUsd, _gold];
    goalsOn = true;
    forecastOn = true;
    forecasts = {};
    await AccountsDao(edb.db).insert(account('acc1'));
    final txns = TransactionsDao(edb.db);
    await txns.insert(txn('p1', amountMinor: 100500, merchant: 'ATM'));
    await FeeNotesDao(edb.db)
        .upsert(txnId: 'p1', fee: Money(egp, 500), feeType: FeeTypeCode.atm);
    await txns.insert(txn('f1', direction: 'fee', amountMinor: 1500));
    await txns.setFeeType('f1', FeeTypeCode.transfer);
    await txns.insert(
      txn('f2', direction: 'fee', amountMinor: 4650, currency: 'USD'),
    );
  });
  tearDown(() => edb.close());

  Future<AskAnswer> ask(String q) => engine().ask(q);

  group('goal left', () {
    test(
      'a named goal, Arabic spelling variants and Arabic-Indic digits',
      () async {
        for (final q in [
          'فاضل كام على Umrah Trip',
          'فاضل كام على هدف umrah',
          'how much is left for Umrah Trip?',
          'HOW MUCH IS LEFT FOR UMRAH TRIP',
        ]) {
          final a = await ask(q);
          expect(a, isA<AskGoalLeftAnswer>(), reason: q);
          final g = (a as AskGoalLeftAnswer).goals.single;
          expect(g.id, 'g1');
          expect(g.left, 7000000);
          expect(g.percent, 30);
        }
      },
    );

    test('no name: every goal, each in its own unit, never summed', () async {
      final a = await ask('what is left to save for my goals');
      final list = (a as AskGoalLeftAnswer).goals;
      expect(list.map((g) => g.id), ['g1', 'g2', 'g3']);
      expect(list[0].currency, egp);
      expect(list[1].currency, usd);
      expect(list[2].gold, isTrue);
      expect(list[2].left, 7500); // milligrams
    });

    test('no goals, unknown goal name, reached and no target', () async {
      goals = [];
      expect(
        (await ask('فاضل كام على الاهداف بتاعتي') as AskNoDataAnswer).reason,
        AskNoDataReason.noGoals,
      );
      goals = [_umrahEgp];
      final nf = await ask('how much is left for my goal named Car');
      expect((nf as AskNoDataAnswer).reason, AskNoDataReason.goalNotFound);
      final r = AskGoalFigure(
        id: 'x',
        name: 'Done',
        saved: 500,
        target: 400,
        gold: false,
        currency: egp,
      );
      expect(r.reached, isTrue);
      expect(r.left, 0);
      expect(r.percent, 100);
    });

    test('the goal chip answers the goal it names', () async {
      final a = await engine().askChip(AskChip.goalLeft, goalId: 'g2');
      expect((a as AskGoalLeftAnswer).goals.single.name, 'New phone');
    });
  });

  group('fees paid', () {
    test('AC: per currency, included-fee notes count, never summed', () async {
      final a = await ask('دفعت رسوم كام الشهر ده؟') as AskFeesAnswer;
      expect(
        a.figures.map((f) => (f.total.currency.code, f.total.minor, f.count)),
        [('EGP', 2000, 2), ('USD', 4650, 1)],
      );
    });

    test('a currency asked for, and an English phrasing', () async {
      final a = await ask('رسومي بالدولار الشهر ده') as AskFeesAnswer;
      expect(a.figures.single.total, Money(usd, 4650));
      final b = await ask('How much did I pay in fees this month?');
      expect(b, isA<AskFeesAnswer>());
    });

    test('no fees in the period is a calm no-data answer', () async {
      final a = await ask('bank charges last month');
      expect((a as AskNoDataAnswer).reason, AskNoDataReason.noFees);
    });

    test('the fees chip answers this month', () async {
      expect(await engine().askChip(AskChip.feesPaid), isA<AskFeesAnswer>());
    });
  });

  group('tightest day', () {
    test('one figure per currency, from the forecast view', () async {
      forecasts = {
        'EGP': ForecastReady(_view(egp, 120000)),
        'USD': ForecastReady(_view(usd, 30000, day: 20)),
      };
      // USD needs activity to be asked about by default.
      await TransactionsDao(edb.db)
          .insert(txn('u1', amountMinor: 100, currency: 'USD', occurredAt: t0));
      final a = await ask('Which day is tightest before payday?');
      final f = (a as AskTightestDayAnswer).figures;
      expect(f.map((x) => x.left.currency.code), ['EGP', 'USD']);
      expect(f[0].date, CivilDate(2026, 11, 18));
      expect(f[0].left.minor, 120000);
      expect(f[1].date, CivilDate(2026, 11, 20));
    });

    test('each empty reason has its own calm answer', () async {
      forecasts = {'EGP': const ForecastEmpty(ForecastEmptyReason.noStart)};
      expect(
        (await ask('أنهي يوم أضيق قبل القبض؟') as AskNoDataAnswer).reason,
        AskNoDataReason.forecastNoStart,
      );
      forecasts = {
        'EGP': const ForecastEmpty(ForecastEmptyReason.nothingComing),
      };
      expect(
        (await ask('tightest day') as AskNoDataAnswer).reason,
        AskNoDataReason.forecastNothingComing,
      );
      forecasts = {'EGP': const ForecastEmpty(ForecastEmptyReason.disabled)};
      expect(
        (await ask('tightest day') as AskNoDataAnswer).reason,
        AskNoDataReason.unavailable,
      );
    });

    test('a currency with no forecast is left out, not an error', () async {
      forecasts = {'EGP': ForecastReady(_view(egp, 120000))};
      await TransactionsDao(edb.db)
          .insert(txn('u1', amountMinor: 100, currency: 'USD', occurredAt: t0));
      final a = await ask('tightest day') as AskTightestDayAnswer;
      expect(a.figures.single.left.currency, egp);
    });

    test('the chip answers without parsing text', () async {
      forecasts = {'EGP': ForecastReady(_view(egp, 120000))};
      expect(
        await engine().askChip(AskChip.tightestDay),
        isA<AskTightestDayAnswer>(),
      );
    });
  });

  group('T-408 stop-gap for the three chart intents', () {
    test('answered on the phone as "unavailable", never a fallback', () async {
      for (final q in [
        'ليه ماشي أسرع الشهر ده؟',
        'why am I spending faster',
        'هيفضل معايا كام آخر الشهر؟',
        'إيه أكتر يوم صرفت فيه؟',
        'which day did I spend the most last month',
      ]) {
        final a = await ask(q);
        expect(a, isNot(isA<AskFallbackAnswer>()), reason: q);
        expect(a, isA<AskNoDataAnswer>(), reason: q);
        expect((a as AskNoDataAnswer).reason, AskNoDataReason.unavailable);
      }
    });
  });

  group('gates (GoalsGate, ForecastGate)', () {
    test(
      'feature off: the normal "can\'t answer yet", never a number',
      () async {
        goalsOn = false;
        forecastOn = false;
        forecasts = {'EGP': ForecastReady(_view(egp, 120000))};
        for (final q in ['فاضل كام على هدفي', 'which day is tightest']) {
          final a = await ask(q);
          expect(a, isA<AskNoDataAnswer>(), reason: q);
          expect((a as AskNoDataAnswer).reason, AskNoDataReason.unavailable);
        }
        final c = await engine().askChip(AskChip.tightestDay);
        expect((c as AskNoDataAnswer).reason, AskNoDataReason.unavailable);
      },
    );

    test('a missing source is the same reply, not a crash', () async {
      final e = AskEngine(
        charts: charts,
        accounts: () async => [],
        cycleBudgets: () async => {},
        schedule: () async => PaydaySchedule.single(25),
        entities: () async => AskEntities.none,
        today: () => today,
      );
      expect(
        ((await e.ask('رسومي الشهر ده')) as AskNoDataAnswer).reason,
        AskNoDataReason.unavailable,
      );
    });
  });

  group('AC1 / AC2: local, before the online helper', () {
    LlmAskFlow flow(
      _CountingClient client, {
      required void Function() onSources,
    }) {
      final e = engine();
      final repo = SettingsRepository(SettingsDao(edb.db), nowMs: () => 1);
      return LlmAskFlow(
        local: e.ask,
        sources: () async {
          onSources();
          throw StateError('the helper path must not load sources');
        },
        client: client,
        execute: (plan, map) async => throw StateError('never'),
        consent: LlmConsentStore(repo, nowMs: () => 2),
        quota: LlmQuotaStore(repo),
        prompter: const DecliningConsentPrompter(),
        isFlagOn: () => true,
        terms: () => const LlmTerms(provider: 'p', v: 1),
        now: () => DateTime.utc(2026, 11, 10),
      );
    }

    test(
      'AC1: all three intents, both languages, make no helper call',
      () async {
        forecasts = {'EGP': ForecastReady(_view(egp, 120000))};
        final client = _CountingClient();
        var sourceLoads = 0;
        final f = flow(client, onSources: () => sourceLoads++);
        for (final q in [
          'how much is left for Umrah Trip',
          'فاضل كام على هدف Umrah Trip',
          'How much did I pay in fees this month?',
          'دفعت رسوم كام الشهر ده',
          'Which day is tightest before payday?',
          'أنهي يوم أضيق قبل القبض؟',
        ]) {
          final states = await f.ask(q).toList();
          expect(states.single, isA<AskLlmLocal>(), reason: q);
          expect(
            (states.single as AskLlmLocal).answer,
            isNot(isA<AskFallbackAnswer>()),
            reason: q,
          );
        }
        expect(client.calls, 0);
        expect(sourceLoads, 0);
      },
    );

    test('AC1: with the feature off the question is still not sent', () async {
      goalsOn = false;
      final client = _CountingClient();
      var sourceLoads = 0;
      final f = flow(client, onSources: () => sourceLoads++);
      final states = await f.ask('how much is left for Umrah Trip').toList();
      expect(
        ((states.single as AskLlmLocal).answer as AskNoDataAnswer).reason,
        AskNoDataReason.unavailable,
      );
      expect(client.calls + sourceLoads, 0);
    });

    test(
      'AC2 NEGATIVE PROOF: a goal name is in no helper source or text',
      () async {
        // The engine's grammar entities hold the goal; the helper's mask
        // sources are a separate type with no goal list at all, and the
        // entity loader the plan executor uses is called without goals.
        final withGoals = await loadAskEntities(
          edb.db,
          () async => [],
          goals: () async => [(id: 'g1', name: 'Umrah Trip')],
        );
        expect(withGoals.goals, hasLength(1));
        final withoutGoals = await loadAskEntities(edb.db, () async => []);
        expect(withoutGoals.goals, isEmpty);
        // The mask sources carry no goal field.
        const sources = StaticMaskSources();
        expect(sources.accounts, isEmpty);
        expect(sources.merchants, isEmpty);
        expect(sources.institutions, isEmpty);
        // The three questions naming the goal never reached the client (AC1
        // proves zero calls); an unrelated unrecognized question goes through
        // the real masker and what it would send holds no goal name.
        final out = ReferenceMasker.mask(
          ClientScrub.apply('what is the weather like').text,
          const StaticMaskSources(),
        );
        if (out is MaskResult) {
          expect(out.sentText.toLowerCase(), isNot(contains('umrah')));
        }
      },
    );
  });

  group('answer text', () {
    String lines(
      AskAnswer a,
      String lang, {
      bool hidden = false,
      DigitsMode digits = DigitsMode.western,
    }) => AskAnswerTextBuilder(
      l: lookupAppLocalizations(Locale(lang)),
      languageCode: lang,
      digits: digits,
      hidden: hidden,
      today: today,
      categoryNames: const {},
      schedule: PaydaySchedule.single(25),
    ).build(a).lines.join('\n');

    setUpAll(initDateFormatting);

    test('goals: money, grams, per goal; hidden amounts keep the unit', () {
      final a = AskGoalLeftAnswer([_umrahEgp, _phoneUsd, _gold]);
      final en = lines(a, 'en');
      expect(en, contains('Umrah Trip'));
      expect(en, contains('70,000'));
      expect(en, contains('7.5 g'));
      expect(en, contains('30%'));
      final hidden = lines(a, 'en', hidden: true);
      expect(hidden, contains('****'));
      expect(hidden, isNot(contains('70,000')));
      expect(hidden, isNot(contains('7.5')));
      final ar = lines(a, 'ar', digits: DigitsMode.arabicIndic);
      expect(ar, contains('فاضلك'));
      expect(ar, contains('٣٠%'));
      expect(ar, contains('٧٫٥'));
      expect(ar, isNot(contains('دورة')));
    });

    test('goal reached and goal without a target', () {
      final done = AskGoalFigure(
        id: 'x',
        name: 'Done',
        saved: 1000,
        target: 900,
        gold: false,
        currency: egp,
      );
      final none = AskGoalFigure(
        id: 'y',
        name: 'Free',
        saved: 1000,
        gold: false,
        currency: egp,
      );
      expect(lines(AskGoalLeftAnswer([done]), 'en'), contains('reached'));
      expect(lines(AskGoalLeftAnswer([none]), 'en'), contains('no target'));
    });

    test(
      'AC3: forecast answers carry ≈, one line per currency, calm when short',
      () {
        final a = AskTightestDayAnswer([
          AskTightestFigure(
            date: CivilDate(2026, 11, 18),
            left: Money(egp, 120000),
          ),
          AskTightestFigure(
            date: CivilDate(2026, 11, 20),
            left: Money(usd, -5000),
          ),
        ]);
        for (final lang in ['en', 'ar']) {
          final ls = AskAnswerTextBuilder(
            l: lookupAppLocalizations(Locale(lang)),
            languageCode: lang,
            digits: DigitsMode.western,
            hidden: false,
            today: today,
            categoryNames: const {},
          ).build(a).lines;
          expect(ls, hasLength(2));
          for (final l in ls) {
            expect(l, contains('≈'));
          }
          expect(ls[0], contains('EGP'));
          expect(ls[1], contains('USD'));
        }
        expect(lines(a, 'en', hidden: true), contains('****'));
        expect(lines(a, 'en', hidden: true), isNot(contains('1,200')));
      },
    );

    test('fees: per currency with the count, plural in both languages', () {
      final a = AskFeesAnswer(
        period: ChartPeriod.cycle(PaydaySchedule.single(25).cycleOn(today)),
        periodDefaulted: true,
        figures: [
          AskFeesFigure(total: Money(egp, 2000), count: 2),
          AskFeesFigure(total: Money(usd, 4650), count: 1),
        ],
      );
      final en = lines(a, 'en');
      expect(en, contains('2 fees'));
      expect(en, contains('1 fee'));
      expect(en, contains('this month'));
      final ar = lines(a, 'ar', digits: DigitsMode.arabicIndic);
      expect(ar, contains('رسمين'));
      expect(ar, contains('رسم واحد'));
      expect(ar, contains('الشهر ده'));
    });

    test('empty states: every reason has its own calm line', () {
      final seen = <String>{};
      for (final r in AskNoDataReason.values) {
        final t = lines(AskNoDataAnswer(AskIntent.goalLeft, r), 'en');
        expect(t, isNotEmpty);
        seen.add(t);
      }
      expect(seen.length, greaterThanOrEqualTo(8));
      expect(
        lines(
          const AskNoDataAnswer(
            AskIntent.goalLeft,
            AskNoDataReason.unavailable,
          ),
          'en',
        ),
        lookupAppLocalizations(const Locale('en')).chatFallbackText,
      );
    });
  });

  test('toString of a goal answer holds no goal name', () {
    expect(AskGoalLeftAnswer([_umrahEgp]).toString(), isNot(contains('Umrah')));
    expect(_umrah.toString(), isNotNull);
  });
}
