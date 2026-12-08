// T-415 (FR-CHAT-08..10, BR-CHT-11..13): the three chart answers, bound
// requests and the FU-538 / FU-539 / FU-544 follow-ups, end to end on an
// encrypted database with synthetic data. Today is Sun 2026-12-06, payday 25:
// the cycle is 25 Nov - 24 Dec (30 days), day 12; the cycle before cut to 12
// days is 25 Oct - 5 Nov.
//
// AC map (docs/04-tasks/tasks/T-415.md):
//  AC1  group 'pace'            budget / no budget / band / drivers / empty
//  AC2  group 'month end'       forecast, USD line, EC-78, switch off, empties
//  AC3  group 'top spend day'   named day, tie, empty, day-kind dropped
//  AC4  group 'askResolved'     calendar month, rolling range, custom range,
//                               compareWith
//  AC5  existing ask / askChip tests are untouched (ask_engine_test)
//  AC6  'a hidden account changes none of the three answers'
//  AC7  group 'redaction'
//  AC8  widget tests: test/features/ask/presentation/ask_chart_answers_view_test.dart
//  plus: never AskFallbackAnswer / never online, FU-538, FU-539, FU-544.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/ask/data/ask_providers.dart';
import 'package:zaghlol/core/backend/backend_client.dart'
    show AbortSignal, AskPlanResponse;
import 'package:zaghlol/core/db/app_database.dart' hide Settings;
import 'package:zaghlol/core/db/daos/accounts_dao.dart';
import 'package:zaghlol/core/db/daos/settings_dao.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/llm/llm_consent.dart';
import 'package:zaghlol/core/llm/llm_gateway_client.dart';
import 'package:zaghlol/core/llm/llm_quota_snapshot.dart';
import 'package:zaghlol/core/settings/settings_repository.dart';
import 'package:zaghlol/features/ask/application/ask_engine.dart';
import 'package:zaghlol/features/ask/application/llm_ask_flow.dart';
import 'package:zaghlol/features/ask/data/llm_ask_client.dart';
import 'package:zaghlol/features/ask/domain/ask_models.dart';
import 'package:zaghlol/features/ask/domain/chart_ask_binding.dart';
import 'package:zaghlol/features/ask/presentation/ask_answer_text.dart';
import 'package:zaghlol/features/forecast/domain/forecast_rules.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/insights/data/chart_repository.dart';
import 'package:zaghlol/features/insights/domain/chart_models.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart';

import '../../../core/db/financial_fixtures.dart';

final egp = Currency.of('EGP');
final usd = Currency.of('USD');
final today = CivilDate(2026, 12, 6);

int at(int y, int m, int d) => DateTime.utc(y, m, d, 10).millisecondsSinceEpoch;

/// A repository whose budgets are set by the test (the budget table's own
/// reading is covered by the chart tests).
class _Repo extends ChartRepository {
  _Repo(super.db);
  final Map<String, int> budgets = {};
  @override
  Future<Money?> overallBudget(Currency currency) async {
    final b = budgets[currency.code];
    return b == null ? null : Money(currency, b);
  }
}

final class _CountingClient implements LlmAskClient {
  int calls = 0;
  @override
  Future<AskPlanResponse> plan({
    required MaskResult masked,
    required LlmLang lang,
    required LlmTerms terms,
    AbortSignal? stop,
    bool forceNewKey = false,
  }) async {
    calls++;
    throw LlmBlocked(LlmBlockReason.flagOff);
  }
}

ForecastView view(
  Currency c,
  int leftMinor, {
  CivilDate? last,
  ForecastStartSource source = ForecastStartSource.balances,
}) {
  final lastDay = last ?? CivilDate(2026, 12, 24);
  final start = Money(c, 500000);
  final result = buildForecast(
    start: start,
    today: today,
    lastDay: lastDay,
    dues: [
      ForecastItem(
        id: 'd1',
        date: CivilDate(2026, 12, 10),
        amount: Money(c, 500000 - leftMinor),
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
    startSource: source,
    everydayPerDay: Money.zero(c),
    everydaySource: EverydaySource.lastThreePeriods,
    setAside: Money.zero(c),
    warnBelow: Money.zero(c),
    today: today,
    lastDay: lastDay,
  );
}

void main() {
  late EncryptedDb edb;
  late _Repo charts;
  var forecastOn = true;
  Map<String, ForecastOutcome> forecasts = {};
  var forecastThrows = false;
  Currency? primary;
  List<AskBudgetFigure> catBudgets = const [];
  var entitiesNow = AskEntities.none;
  var n = 0;

  AskEngine engine({bool noForecastSource = false}) => AskEngine(
    charts: charts,
    accounts: () async => [],
    cycleBudgets: () async => {},
    schedule: () async => PaydaySchedule.single(25),
    entities: () async => entitiesNow,
    today: () => today,
    forecast: noForecastSource
        ? null
        : (c) async {
            if (forecastThrows) throw StateError('boom');
            return forecasts[c.code] ??
                const ForecastEmpty(ForecastEmptyReason.noStart);
          },
    forecastEnabled: () => forecastOn,
    primaryCurrency: () => primary,
    categoryBudgets: (id, cycle) async => catBudgets,
  );

  Future<void> add(
    int amount,
    CivilDate day, {
    String? category,
    String currency = 'EGP',
    String account = 'acc1',
  }) => edb.db
      .into(edb.db.transactions)
      .insert(
        txn(
          't${n++}',
          accountId: account,
          amountMinor: amount,
          currency: currency,
        ).copyWith(
          occurredAt: Value(at(day.year, day.month, day.day)),
          categoryId: Value(category),
        ),
      );

  /// Cycle before (25 Oct - 5 Nov are the compared days): dining 400.00,
  /// transport 300.00, groceries 1,000.00, other 2,654.00 = 4,354.00.
  /// This cycle by day 12 (25 Nov - 6 Dec): dining +620.00, transport
  /// +210.00, other [otherNow], groceries 1,000.00.
  Future<void> seedPace({
    int otherNow = 265400,
    String currency = 'EGP',
  }) async {
    final prev = CivilDate(2026, 10, 30);
    final cur = CivilDate(2026, 12, 3);
    await add(40000, prev, category: 'dining', currency: currency);
    await add(30000, prev, category: 'transport', currency: currency);
    await add(100000, prev, category: 'groceries', currency: currency);
    await add(265400, prev, category: 'other', currency: currency);
    await add(102000, cur, category: 'dining', currency: currency);
    await add(51000, cur, category: 'transport', currency: currency);
    await add(100000, cur, category: 'groceries', currency: currency);
    await add(otherNow, cur, category: 'other', currency: currency);
  }

  Future<AskAnswer> ask(String q) => engine().ask(q);

  String text(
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
    categoryNames: const {
      'dining': 'Dining',
      'transport': 'Transport',
      'groceries': 'Groceries',
      'other': 'Other',
    },
    schedule: PaydaySchedule.single(25),
  ).build(a).lines.join('\n');

  setUpAll(initDateFormatting);

  setUp(() async {
    edb = await EncryptedDb.open(background: false);
    charts = _Repo(edb.db);
    forecastOn = true;
    forecasts = {};
    forecastThrows = false;
    primary = null;
    catBudgets = const [];
    entitiesNow = AskEntities.none;
    await AccountsDao(edb.db).insert(account('acc1'));
    for (final c in ['dining', 'transport', 'groceries', 'other']) {
      await edb.db
          .into(edb.db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: c,
              nameAr: c,
              nameEn: c,
              icon: 'x',
              color: '#000000',
              bucket: 'wants',
              sort: 0,
            ),
          );
    }
  });
  tearDown(() => edb.close());

  group('pace', () {
    test('AC1: 5,184.00 on day 12 of a 12,000.00 budget is about 8 % faster '
        'with its two drivers', () async {
      charts.budgets['EGP'] = 1200000;
      await seedPace();
      final a = await ask('ليه ماشي أسرع الشهر ده؟') as AskPaceAnswer;
      final f = a.figures.single;
      expect(f.state, PaceState.faster);
      expect(f.bp, 800);
      expect(f.day, 12);
      expect(f.spent, Money(egp, 518400));
      expect(f.ideal, Money(egp, 480000));
      expect(f.hasBudget, isTrue);
      expect(f.comparedRange.from, CivilDate(2026, 10, 25));
      expect(f.comparedRange.to, CivilDate(2026, 11, 5));
      expect(f.drivers.map((d) => (d.categoryId, d.delta.minor)), [
        ('dining', 62000),
        ('transport', 21000),
      ]);
      final en = text(a, 'en');
      expect(en, contains('about 8% ahead'));
      expect(en, contains('4,800.00'));
      expect(en, contains('5,184.00'));
      expect(en, contains('Dining (+'));
      expect(en, contains('620.00'));
      expect(en, contains('210.00'));
      expect(en, contains('Transport'));
      final ar = text(a, 'ar', digits: DigitsMode.arabicIndic);
      expect(ar, contains('٨%'));
      expect(ar, contains('١٢'));
      expect(ar, contains('٤٬٨٠٠'));
    });

    test('AC1: 4,500.00 is under pace, with no drivers line', () async {
      charts.budgets['EGP'] = 1200000;
      await seedPace(otherNow: 265400 - 68400);
      final f = (await ask(
        'why am I spending faster',
      ) as AskPaceAnswer).figures.single;
      expect(f.spent.minor, 450000);
      expect(f.state, PaceState.slower);
      expect(f.drivers, isEmpty);
      final en = text(
        AskPaceAnswer(cycle: ChartPeriod(today, today), figures: [f]),
        'en',
      );
      expect(en, contains('under'));
      expect(en, isNot(contains('jumped')));
      expect(en, isNot(contains('rose most')));
    });

    test('AC1: the +-3 % band is on pace; exactly +-300 bp is not', () async {
      charts.budgets['EGP'] = 1200000; // ideal 4,800.00 => 480000
      Future<PaceState> stateFor(int otherNow) async {
        await edb.db.delete(edb.db.transactions).go();
        // The repository memoizes reads: a fresh one per data set.
        charts = _Repo(edb.db)..budgets['EGP'] = 1200000;
        await seedPace(otherNow: otherNow);
        final a = await engine().ask('pace') as AskPaceAnswer;
        return a.figures.single.state;
      }

      // spent = 252... + otherNow; base without other = 253000.
      // +-3 % of 480000 is 14400; the band compares the rounded bp.
      expect(await stateFor(480000 - 253000 + 14400 - 144), PaceState.onPace);
      expect(await stateFor(480000 - 253000 + 14400), PaceState.faster);
      expect(await stateFor(480000 - 253000 - 14400), PaceState.slower);
      expect(await stateFor(480000 - 253000 - 14400 + 144), PaceState.onPace);
      expect(await stateFor(480000 - 253000), PaceState.onPace);
    });

    test(
      'AC1: no budget compares with the same days of the cycle before',
      () async {
        await seedPace();
        final a = await ask('ليه ماشي أسرع الشهر ده؟') as AskPaceAnswer;
        final f = a.figures.single;
        expect(f.hasBudget, isFalse);
        expect(f.compared, Money(egp, 435400));
        expect(f.state, PaceState.faster);
        expect(f.drivers, isNotEmpty);
        final en = text(a, 'en');
        expect(en, contains('No budget set'));
        expect(en, contains('830.00\u2069 more'));
      },
    );

    test(
      'AC1: nothing rose clearly says so (chatAnswerPaceNoDrivers)',
      () async {
        for (final c in ['dining', 'transport', 'groceries', 'other']) {
          await add(100000, CivilDate(2026, 10, 30), category: c);
          await add(105000, CivilDate(2026, 12, 3), category: c);
        }
        final a = await ask('why am I spending faster') as AskPaceAnswer;
        expect(a.figures.single.state, PaceState.faster);
        expect(a.figures.single.drivers, isEmpty);
        expect(text(a, 'en'), contains('No single category jumped'));
        expect(text(a, 'ar'), contains('مفيش تصنيف واحد زاد أوي'));
      },
    );

    test(
      'a period named in the question is ignored: always this cycle',
      () async {
        charts.budgets['EGP'] = 1200000;
        await seedPace();
        final a =
            await ask('why am I spending faster last month') as AskPaceAnswer;
        expect(
          a.cycle,
          ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 24)),
        );
      },
    );

    test(
      'two currencies: one figure each, primary first, never summed',
      () async {
        charts.budgets['EGP'] = 1200000;
        charts.budgets['USD'] = 100000;
        await seedPace();
        await seedPace(currency: 'USD');
        primary = usd;
        final a = await ask('ليه ماشي أسرع الشهر ده؟') as AskPaceAnswer;
        expect(a.figures.map((f) => f.spent.currency.code), ['USD', 'EGP']);
        final en = text(a, 'en');
        expect(en.split('\n'), hasLength(2));
        expect(en.split('\n').first, startsWith('In USD'));
        primary = null;
        final b = await ask('ليه ماشي أسرع الشهر ده؟') as AskPaceAnswer;
        expect(b.figures.map((f) => f.spent.currency.code), ['EGP', 'USD']);
        // The currency asked for.
        final c = await ask('ليه ماشي أسرع بالدولار') as AskPaceAnswer;
        expect(c.figures.single.spent.currency, usd);
      },
    );

    test('nothing spent this cycle: the existing no-data answer', () async {
      await add(1000, CivilDate(2026, 10, 30), category: 'dining');
      final a = await ask('pace');
      expect(a, isA<AskNoDataAnswer>());
      expect((a as AskNoDataAnswer).reason, AskNoDataReason.noTransactions);
      expect(text(a, 'en'), 'There\'s no data for that period.');
    });

    test('the chip-row function is the answer\'s function', () async {
      charts.budgets['EGP'] = 1200000;
      await seedPace();
      final e = engine();
      final fromChip = await e.paceFor(egp);
      final a = await e.ask('pace') as AskPaceAnswer;
      expect(fromChip!.state, a.figures.single.state);
      expect(fromChip.bp, a.figures.single.bp);
      expect(await e.paceFor(usd), isNull);
    });

    test(
      'askPaceProvider (the chip label) reads the answer\'s function',
      () async {
        charts.budgets['EGP'] = 1200000;
        await seedPace();
        final container = ProviderContainer(
          overrides: [askEngineProvider.overrideWith((ref) async => engine())],
        );
        addTearDown(container.dispose);
        final fromProvider = await container.read(
          askPaceProvider('EGP').future,
        );
        final a = await engine().ask('pace') as AskPaceAnswer;
        expect(fromProvider!.state, a.figures.single.state);
        expect(fromProvider.state, PaceState.faster);
        expect(await container.read(askPaceProvider('USD').future), isNull);
      },
    );

    test(
      'FU-539: "am I spending faster than last month" is answered',
      () async {
        await seedPace();
        expect(
          await ask('am I spending faster than last month'),
          isA<AskPaceAnswer>(),
        );
      },
    );
  });

  group('month end', () {
    test(
      'AC2: ≈ amount for 24 Dec, the starting-point line, a USD line',
      () async {
        forecasts = {
          'EGP': ForecastReady(view(egp, 135000)),
          'USD': ForecastReady(view(usd, 20000)),
        };
        await add(100, CivilDate(2026, 12, 1), currency: 'USD');
        final a = await ask('هيفضل معايا كام آخر الشهر؟') as AskMonthEndAnswer;
        expect(a.figures.map((f) => f.left.currency.code), ['EGP', 'USD']);
        expect(a.figures.first.date, CivilDate(2026, 12, 24));
        expect(a.figures.first.left, Money(egp, 135000));
        final en = text(a, 'en');
        expect(en, contains('1,350.00'));
        expect(en, contains('Starts from your known balances'));
        expect(en.split('\n'), hasLength(2));
        final ar = text(a, 'ar', digits: DigitsMode.arabicIndic);
        expect(ar, contains('≈'));
        expect(ar, contains('١٬٣٥٠'));
        expect(ar, contains('ج.م'));
      },
    );

    test(
      'a budget start has its own line; a negative estimate is calm',
      () async {
        forecasts = {
          'EGP': ForecastReady(
            view(egp, -20000, source: ForecastStartSource.budgetLeft),
          ),
        };
        final a = await ask('how much will I have left at month end');
        final en = text(a, 'en');
        expect(en, contains('short by ≈'));
        expect(en, contains('200.00'));
        expect(en, contains("what's left in your budget"));
        expect(en, isNot(contains('-')));
      },
    );

    test('primary currency first', () async {
      forecasts = {
        'EGP': ForecastReady(view(egp, 135000)),
        'USD': ForecastReady(view(usd, 20000)),
      };
      await add(100, CivilDate(2026, 12, 1), currency: 'USD');
      primary = usd;
      final a = await ask('month end') as AskMonthEndAnswer;
      expect(a.figures.first.left.currency, usd);
    });

    test('EC-78: no payday reads the calendar month end', () {
      final cycle = PaydaySchedule.single(1).cycleOn(today);
      expect(forecastLastDay(today, cycle.end), CivilDate(2026, 12, 31));
    });

    test('EC-78: the answer names the forecast\'s own last day', () async {
      forecasts = {
        'EGP': ForecastReady(view(egp, 135000, last: CivilDate(2026, 12, 31))),
      };
      final a = await ask('month end left') as AskMonthEndAnswer;
      expect(a.figures.single.date, CivilDate(2026, 12, 31));
    });

    test(
      'switch off, no source and each empty reason are calm local answers',
      () async {
        forecasts = {'EGP': ForecastReady(view(egp, 135000))};
        forecastOn = false;
        var a = await ask('هيفضل معايا كام آخر الشهر؟');
        expect((a as AskNoDataAnswer).reason, AskNoDataReason.unavailable);
        forecastOn = true;
        a = await engine(noForecastSource: true).ask('month end left');
        expect((a as AskNoDataAnswer).reason, AskNoDataReason.unavailable);
        for (final (r, want) in [
          (ForecastEmptyReason.noStart, AskNoDataReason.forecastNoStart),
          (
            ForecastEmptyReason.nothingComing,
            AskNoDataReason.forecastNothingComing,
          ),
          (ForecastEmptyReason.disabled, AskNoDataReason.unavailable),
        ]) {
          forecasts = {'EGP': ForecastEmpty(r)};
          final b = await ask('month end left');
          expect((b as AskNoDataAnswer).reason, want, reason: '$r');
          expect(text(b, 'en'), isNotEmpty);
        }
      },
    );
  });

  group('top spend day', () {
    Future<void> seedNovember() async {
      await add(194000, CivilDate(2026, 11, 13), category: 'groceries');
      await add(30000, CivilDate(2026, 11, 13), category: 'dining');
      await add(100000, CivilDate(2026, 11, 20), category: 'dining');
    }

    test(
      'AC3: November\'s Fri 13 Nov is named with its biggest category',
      () async {
        await seedNovember();
        final a = await engine().askResolved(
          ChartAskBinding(
            intent: AskIntent.topSpendDay,
            currencyCode: 'EGP',
            period: ChartPeriod.month(2026, 11),
          ),
        ) as AskTopSpendDayAnswer;
        final f = a.figures.single;
        expect(f.day, CivilDate(2026, 11, 13));
        expect(f.amount, Money(egp, 224000));
        expect(f.categoryId, 'groceries');
        final en = text(a, 'en');
        expect(en, contains('Friday'));
        expect(en, contains('13'));
        expect(en, contains('2,240.00'));
        expect(en, contains('the biggest share on Groceries'));
        expect(text(a, 'ar'), contains('وأكبر جزء منه على'));
        expect(text(a, 'ar'), isNot(contains('وأغلبه')));
      },
    );

    test('AC3: a tie goes to the later day; uncategorised is named', () async {
      await add(50000, CivilDate(2026, 12, 1));
      await add(50000, CivilDate(2026, 12, 3));
      final a = await ask('اكتر يوم صرفت فيه') as AskTopSpendDayAnswer;
      expect(a.figures.single.day, CivilDate(2026, 12, 3));
      expect(a.figures.single.categoryId, isNull);
      expect(text(a, 'en'), contains('Uncategorized'));
    });

    test('AC3: an empty period is the existing no-data answer', () async {
      final a = await ask('which day was my most expensive');
      expect((a as AskNoDataAnswer).reason, AskNoDataReason.noTransactions);
    });

    test(
      'a day-kind period from the cue word is dropped: month default',
      () async {
        await add(50000, CivilDate(2026, 12, 1));
        await add(70000, CivilDate(2026, 12, 3));
        final a =
            await ask('اكتر يوم صرفت فيه النهارده') as AskTopSpendDayAnswer;
        expect(
          a.period,
          ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 24)),
        );
        expect(a.figures.single.day, CivilDate(2026, 12, 3));
      },
    );

    test('a past period is named by its range, in both languages', () async {
      await seedNovember();
      final a = await engine().askResolved(
        ChartAskBinding(
          intent: AskIntent.topSpendDay,
          currencyCode: 'EGP',
          period: ChartPeriod.month(2026, 11),
        ),
      );
      // With a payday schedule a calendar month is a range, not "this month".
      expect(text(a, 'en'), contains('from Nov 1, 2026 to Nov 30, 2026'));
      expect(text(a, 'ar'), isNotEmpty);
    });

    test('two currencies: one day each, never summed', () async {
      await seedNovember();
      await add(900, CivilDate(2026, 11, 15), currency: 'USD');
      final a = await engine().askResolved(
        ChartAskBinding(
          intent: AskIntent.topSpendDay,
          currencyCode: '',
          period: ChartPeriod.month(2026, 11),
        ),
      ) as AskTopSpendDayAnswer;
      expect(a.figures.map((f) => f.amount.currency.code), ['EGP', 'USD']);
      expect(text(a, 'en').split('\n').first, startsWith('In EGP'));
    });

    test('FU-539: «اكتر يوم صرفت فيه» is answered', () async {
      await add(1000, CivilDate(2026, 12, 1));
      expect(await ask('اكتر يوم صرفت فيه'), isA<AskTopSpendDayAnswer>());
    });
  });

  group('askResolved (BR-CHT-11)', () {
    Future<void> seedRanges() async {
      await add(1000, CivilDate(2026, 11, 3));
      await add(2000, CivilDate(2026, 11, 20));
      await add(4000, CivilDate(2026, 11, 28));
      await add(8000, CivilDate(2026, 12, 2));
    }

    Future<AskSpendAnswer> spend(ChartPeriod p) async =>
        await engine().askResolved(
          ChartAskBinding(
            intent: AskIntent.spend,
            currencyCode: 'EGP',
            period: p,
          ),
        ) as AskSpendAnswer;

    test('a calendar month answers for exactly that month', () async {
      await seedRanges();
      final a = await spend(ChartPeriod.month(2026, 11));
      expect(a.period, ChartPeriod.month(2026, 11));
      expect(a.figures.single.minor, 7000);
    });

    test('a rolling range answers for exactly that range', () async {
      await seedRanges();
      final p = ChartPeriod(today.plusDays(-13), today); // 23 Nov - 6 Dec
      final a = await spend(p);
      expect(a.period, p);
      expect(a.figures.single.minor, 12000);
    });

    test('a custom range answers for exactly that range', () async {
      await seedRanges();
      final p = ChartPeriod(CivilDate(2026, 11, 2), CivilDate(2026, 11, 20));
      final a = await spend(p);
      expect(a.period, p);
      expect(a.figures.single.minor, 3000);
      expect(text(a, 'en'), contains('from Nov 2, 2026 to Nov 20, 2026'));
    });

    test('comparePeriods uses the given compareWith', () async {
      await seedRanges();
      final cur = ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 6));
      final prev = ChartPeriod(CivilDate(2026, 11, 1), CivilDate(2026, 11, 24));
      final a = await engine().askResolved(
        ChartAskBinding(
          intent: AskIntent.comparePeriods,
          currencyCode: 'EGP',
          period: cur,
          compareWith: prev,
        ),
      ) as AskCompareAnswer;
      expect(a.current, cur);
      expect(a.previous, prev);
      expect(a.figures.single.current.minor, 12000);
      expect(a.figures.single.previous.minor, 3000);
    });

    test('no compareWith: the period before; no period: this month', () async {
      await seedRanges();
      final a = await engine().askResolved(
        const ChartAskBinding(
          intent: AskIntent.comparePeriods,
          currencyCode: 'EGP',
        ),
      ) as AskCompareAnswer;
      expect(
        a.current,
        ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 24)),
      );
      expect(
        a.previous,
        ChartPeriod(CivilDate(2026, 10, 25), CivilDate(2026, 11, 24)),
      );
    });

    test('the currency of the binding limits the answer', () async {
      await seedRanges();
      await add(500, CivilDate(2026, 12, 1), currency: 'USD');
      final a = await engine().askResolved(
        const ChartAskBinding(intent: AskIntent.spend, currencyCode: 'USD'),
      ) as AskSpendAnswer;
      expect(a.figures.single.currency, usd);
    });

    test(
      'a failing read is the unavailable answer, never a fallback',
      () async {
        final e = AskEngine(
          charts: charts,
          accounts: () async => [],
          cycleBudgets: () async => {},
          schedule: () async => throw StateError('x'),
          entities: () async => AskEntities.none,
          today: () => today,
        );
        final a = await e.askResolved(
          const ChartAskBinding(
            intent: AskIntent.paceDrivers,
            currencyCode: 'EGP',
          ),
        );
        expect(a, isA<AskUnavailableAnswer>());
      },
    );
  });

  group('hidden accounts', () {
    test(
      'AC6: a row on a «مش بتاعي» account changes none of the three',
      () async {
        charts.budgets['EGP'] = 1200000;
        await seedPace();
        forecasts = {'EGP': ForecastReady(view(egp, 135000))};
        Future<List<String>> all() async => [
          text(await ask('pace'), 'en'),
          text(await ask('month end left'), 'en'),
          text(
            await engine().askResolved(
              ChartAskBinding(
                intent: AskIntent.topSpendDay,
                currencyCode: 'EGP',
                period: ChartPeriod(
                  CivilDate(2026, 11, 25),
                  CivilDate(2026, 12, 24),
                ),
              ),
            ),
            'en',
          ),
        ];
        final before = await all();
        await edb.db
            .into(edb.db.accounts)
            .insert(
              account('hid', last4: '9999').copyWith(isHidden: const Value(1)),
            );
        await add(
          9999900,
          CivilDate(2026, 12, 4),
          category: 'dining',
          account: 'hid',
        );
        await add(
          9999900,
          CivilDate(2026, 10, 28),
          category: 'dining',
          account: 'hid',
        );
        expect(await all(), before);
      },
    );
  });

  group('never online, never a fallback', () {
    const questions = [
      'ليه ماشي أسرع الشهر ده؟',
      'why am I spending faster',
      'am I spending faster than last month',
      'هيفضل معايا كام آخر الشهر؟',
      'how much will I have left at month end',
      'اكتر يوم صرفت فيه',
      'which day did I spend the most last month',
    ];

    test('empty data, gates off, no source and a failing source', () async {
      for (final setup in <void Function()>[
        () {},
        () => forecastOn = false,
        () => forecastThrows = true,
      ]) {
        forecastOn = true;
        forecastThrows = false;
        setup();
        for (final q in questions) {
          final a = await ask(q);
          expect(a, isNot(isA<AskFallbackAnswer>()), reason: q);
        }
      }
      for (final q in questions) {
        expect(
          await engine(noForecastSource: true).ask(q),
          isNot(isA<AskFallbackAnswer>()),
          reason: q,
        );
      }
      for (final i in [
        AskIntent.paceDrivers,
        AskIntent.monthEndLeft,
        AskIntent.topSpendDay,
      ]) {
        final a = await engine().askResolved(
          ChartAskBinding(intent: i, currencyCode: 'EGP'),
        );
        expect(a, isNot(isA<AskFallbackAnswer>()), reason: '$i');
      }
    });

    test('through LlmAskFlow: local, no helper call, no source load', () async {
      forecasts = {'EGP': ForecastReady(view(egp, 135000))};
      await seedPace();
      final client = _CountingClient();
      var sourceLoads = 0;
      final flow = LlmAskFlow(
        local: engine().ask,
        sources: () async {
          sourceLoads++;
          throw StateError('the helper path must not load sources');
        },
        client: client,
        execute: (plan, map) async => throw StateError('never'),
        consent: LlmConsentStore(
          SettingsRepository(SettingsDao(edb.db), nowMs: () => 1),
          nowMs: () => 2,
        ),
        quota: LlmQuotaStore(
          SettingsRepository(SettingsDao(edb.db), nowMs: () => 1),
        ),
        prompter: const DecliningConsentPrompter(),
        isFlagOn: () => true,
        terms: () => const LlmTerms(provider: 'p', v: 1),
        now: () => DateTime.utc(2026, 12, 6),
      );
      for (final q in [...questions, 'فاضل كام للسفر']) {
        entitiesNow = const AskEntities(
          categories: [
            AskEntity('travel', ['سفر', 'Travel']),
          ],
          goals: [
            AskEntity('g1', ['سفر', 'Travel'], partial: true),
          ],
        );
        final states = await flow.ask(q).toList();
        expect(states.single, isA<AskLlmLocal>(), reason: q);
        expect(
          (states.single as AskLlmLocal).answer,
          isNot(isA<AskFallbackAnswer>()),
          reason: q,
        );
      }
      expect(client.calls, 0);
      expect(sourceLoads, 0);
    });
  });

  group('FU-538: a name that is both a goal and a category', () {
    setUp(() {
      entitiesNow = const AskEntities(
        categories: [
          AskEntity('travel', ['سفر', 'Travel']),
        ],
        goals: [
          AskEntity('g1', ['سفر', 'Travel'], partial: true),
        ],
      );
    });

    test('stays on the phone as a local answer, in both languages', () async {
      for (final q in [
        'فاضل كام للسفر',
        'how much is left for travel',
        'فاضل كام على السفر',
      ]) {
        final a = await ask(q);
        expect(a, isNot(isA<AskFallbackAnswer>()), reason: q);
        // T-429: answered from the category (no budget, no spend here).
        expect(a, isA<AskNoDataAnswer>(), reason: q);
        expect(
          (a as AskNoDataAnswer).reason,
          AskNoDataReason.noTransactions,
          reason: q,
        );
        expect(text(a, 'en'), isNotEmpty);
      }
    });

    test('with a goal word it is still the goal', () async {
      expect(await ask('فاضل كام لهدف السفر'), isA<AskNoDataAnswer>());
      // (no goals source in this engine: the goal answer is the local "off")
    });
  });

  group('FU-544: select cases', () {
    test('each case key is exactly the string the ARB message branches on', () {
      expect(
        [for (final c in AskCase.values) c.key],
        ['up', 'down', 'left', 'other'],
      );
      expect(paceCase(PaceState.faster), AskCase.up);
      expect(paceCase(PaceState.slower), AskCase.down);
      expect(paceCase(PaceState.onPace), AskCase.other);
      expect(monthEndCase(Money(egp, 0)), AskCase.left);
      expect(monthEndCase(Money(egp, 5)), AskCase.left);
      expect(monthEndCase(Money(egp, -5)), AskCase.other);
    });

    test('each key reaches its own branch of the message, not `other`', () {
      for (final lang in ['en', 'ar']) {
        final l = lookupAppLocalizations(Locale(lang));
        final pace = {
          for (final c in [AskCase.up, AskCase.down, AskCase.other])
            c: l.chatAnswerPace(c.key, '12', 'S', '8%', 'I'),
        };
        expect(pace.values.toSet(), hasLength(3), reason: lang);
        final me = {
          for (final c in [AskCase.left, AskCase.other])
            c: l.chatAnswerMonthEnd(c.key, 'D', 'A'),
        };
        expect(me.values.toSet(), hasLength(2), reason: lang);
        final nb = {
          for (final c in [AskCase.up, AskCase.down, AskCase.other])
            c: l.chatAnswerPaceNoBudget(c.key, 'S', 'D', 'R'),
        };
        expect(nb.values.toSet(), hasLength(3), reason: lang);
      }
    });
  });

  group('redaction and poses', () {
    test('AC7: toString prints no amount, name, id or date', () async {
      const b = ChartAskBinding(
        intent: AskIntent.topSpendDay,
        currencyCode: 'EGP',
        categoryId: 'secret-cat',
      );
      expect('$b', 'ChartAskBinding(<redacted>)');
      final answers = <AskAnswer>[
        AskPaceAnswer(
          cycle: ChartPeriod(today, today),
          figures: [
            AskPaceFigure(
              state: PaceState.faster,
              bp: 800,
              day: 12,
              spent: Money(egp, 518400),
              compared: Money(egp, 435400),
              comparedRange: ChartPeriod(today, today),
              drivers: [
                AskPaceDriver(
                  categoryId: 'secret-cat',
                  delta: Money(egp, 62000),
                ),
              ],
            ),
          ],
        ),
        AskMonthEndAnswer([
          AskMonthEndFigure(
            date: today,
            left: Money(egp, 135000),
            startSource: ForecastStartSource.balances,
            asOf: today,
          ),
        ]),
        AskTopSpendDayAnswer(
          period: ChartPeriod(today, today),
          periodDefaulted: false,
          figures: [
            AskTopDayFigure(
              day: today,
              amount: Money(egp, 194000),
              categoryId: 'secret-cat',
            ),
          ],
        ),
      ];
      for (final a in answers) {
        final s = '$a';
        expect(s, endsWith('(<redacted>)'));
        for (final bad in ['1940', '5184', '1350', 'secret', '2026', 'EGP']) {
          expect(s, isNot(contains(bad)));
        }
      }
    });

    test('poses: pace professor, month end tourGuide, top day proud', () {
      final pace = AskPaceAnswer(
        cycle: ChartPeriod(today, today),
        figures: const [],
      );
      expect(askAnswerMood(pace), ZaghlolMoment.professor);
      expect(
        askAnswerMood(const AskMonthEndAnswer([])),
        ZaghlolMoment.tourGuide,
      );
      expect(
        askAnswerMood(
          AskTopSpendDayAnswer(
            period: ChartPeriod(today, today),
            periodDefaulted: true,
            figures: const [],
          ),
        ),
        ZaghlolMoment.proud,
      );
      for (final a in [pace, const AskMonthEndAnswer([])]) {
        expect(askAnswerMood(a), isNot(ZaghlolMoment.shocked));
      }
    });

    test(
      'hide amounts: masks for every amount, the percentage stays',
      () async {
        charts.budgets['EGP'] = 1200000;
        await seedPace();
        forecasts = {'EGP': ForecastReady(view(egp, 135000))};
        final pace = text(await ask('pace'), 'en', hidden: true);
        expect(pace, contains('****'));
        expect(pace, contains('8%'));
        for (final bad in ['5,184', '4,800', '620', '210']) {
          expect(pace, isNot(contains(bad)));
        }
        final me = text(await ask('month end left'), 'en', hidden: true);
        expect(me, contains('****'));
        expect(me, isNot(contains('1,350')));
      },
    );
  });

  group('T-429: ask answers', () {
    test('biggest expense without a place has no "at Overall"', () async {
      await add(200500, CivilDate(2026, 12, 2), category: 'dining');
      final a = await ask('اكبر مصروف الشهر ده') as AskBiggestAnswer;
      expect(a.figures.single.merchant, isNull);
      final ar = text(a, 'ar');
      final en = text(a, 'en');
      expect(ar, isNot(contains('عند')));
      expect(ar, isNot(contains('الإجمالي')));
      expect(ar, contains('(dining)'.replaceAll('dining', 'Dining')));
      expect(en, isNot(contains(' at ')));
      expect(en, contains('(Dining)'));
      // No known category: no parentheses at all.
      final plain = AskBiggestAnswer(
        period: a.period,
        periodDefaulted: true,
        figures: [
          BiggestExpense(
            id: 'x',
            amount: Money(egp, 100),
            date: CivilDate(2026, 12, 2),
          ),
        ],
      );
      expect(text(plain, 'en'), isNot(contains('(')));
      expect(text(plain, 'ar'), isNot(contains('(')));
    });

    test('a place keeps "at"', () {
      final a = AskBiggestAnswer(
        period: ChartPeriod(CivilDate(2026, 11, 25), CivilDate(2026, 12, 24)),
        periodDefaulted: true,
        figures: [
          BiggestExpense(
            id: 'x',
            amount: Money(egp, 100),
            date: CivilDate(2026, 12, 2),
            merchant: 'Carrefour',
          ),
        ],
      );
      expect(text(a, 'en'), contains('at Carrefour'));
      expect(text(a, 'ar'), contains('عند Carrefour'));
    });

    test(
      'multi-currency lines lead with the currency name, not the code',
      () async {
        await seedPace(currency: 'EGP');
        await seedPace(currency: 'USD');
        final a = await ask('ليه ماشي أسرع الشهر ده؟');
        final ar = text(a, 'ar');
        expect(ar, contains('بالجنيه:'));
        expect(ar, contains('بالدولار:'));
        expect(ar, isNot(contains('بـEGP')));
        expect(ar, isNot(contains('بـUSD')));
        expect(text(a, 'en'), contains('In EGP:'));
        // A currency with no name copy keeps its code.
        expect(
          lookupAppLocalizations(const Locale('ar'))
              .chatAnswerCurrencyLead('JPY'),
          'بـJPY:',
        );
      },
    );

    test('pace without a budget prints the compared range', () async {
      await seedPace();
      final a = await ask('ليه ماشي أسرع الشهر ده؟');
      expect(text(a, 'en'), contains('(from Oct 25, 2026 to Nov 5, 2026)'));
      final ar = text(a, 'ar', digits: DigitsMode.arabicIndic);
      expect(ar, contains('٢٥'));
      expect(ar, isNot(contains('{range}')));
    });

    test('tightest day says approximate once', () {
      for (final lang in ['ar', 'en']) {
        final l = lookupAppLocalizations(Locale(lang));
        for (final t in [
          l.chatAnswerTightest('D', 'A'),
          l.chatAnswerTightestShort('D', 'A'),
        ]) {
          expect(t, contains('≈'), reason: lang);
          expect(t, isNot(contains('تقريبًا')), reason: lang);
          expect(t, isNot(contains('approximately')), reason: lang);
        }
      }
    });

    test('left for a category with a budget answers its budget', () async {
      entitiesNow = const AskEntities(
        categories: [
          AskEntity('dining', ['اكل', 'Dining']),
        ],
      );
      catBudgets = [
        AskBudgetFigure(
          budget: Money(egp, 300000),
          spent: Money(egp, 120000),
          remaining: Money(egp, 180000),
        ),
      ];
      for (final q in ['فاضل كام للاكل', 'how much is left for dining']) {
        final a = await ask(q);
        expect(a, isA<AskBudgetAnswer>(), reason: q);
        expect((a as AskBudgetAnswer).categoryId, 'dining');
        expect(text(a, 'en'), contains('1,800.00'));
        expect(text(a, 'en'), contains('Dining'));
        expect(text(a, 'ar', hidden: true), contains('****'));
      }
    });

    test('left for a category without a budget answers its spend', () async {
      entitiesNow = const AskEntities(
        categories: [
          AskEntity('dining', ['اكل', 'Dining']),
        ],
      );
      await add(45000, CivilDate(2026, 12, 3), category: 'dining');
      final a = await ask('فاضل كام للاكل');
      expect(a, isA<AskSpendAnswer>());
      expect(text(a, 'en'), contains('450.00'));
    });

    test('left for a place answers its spend, never online', () async {
      entitiesNow = const AskEntities(
        merchants: [
          AskEntity('m1', ['كارفور', 'Carrefour']),
        ],
      );
      final a = await ask('فاضل كام لكارفور');
      expect(a, isNot(isA<AskFallbackAnswer>()));
      expect(a, isNot(isA<AskUnavailableAnswer>()));
    });
  });
}
