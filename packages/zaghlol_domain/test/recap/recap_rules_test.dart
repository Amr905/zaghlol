import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

final egp = Currency.of('EGP');
Money m(int v) => Money(egp, v);

RecapFigures figs({
  int income = 10000,
  int spend = 6000,
  bool over = false,
  int days = 20,
  int? saved = 4000,
  int? prevBest,
  String? merchant = 'm1',
  int visits = 5,
  int? weekday = 3,
  String? cat = 'c1',
  int? catBps = 1200,
  int? goals = 500,
}) => RecapFigures(
  income: m(income),
  netSpend: m(spend),
  overBudget: over,
  daysWithData: days,
  savedBps: saved,
  previousBestSavedBps: prevBest,
  topMerchantKey: merchant,
  topMerchantVisits: visits,
  quietestWeekday: weekday,
  categoryChangeId: cat,
  categoryChangeBps: catBps,
  goalEntriesTotal: goals == null ? null : m(goals),
);

Iterable<RecapCardKind> kinds(RecapPlan p) => p.cards.map((c) => c.kind);

void main() {
  test('fewer than 14 days: no recap; exactly 14: recap', () {
    expect(selectRecap(figs(days: 13)), isNull);
    expect(selectRecap(figs(days: 14)), isNotNull);
  });

  test('good month with full data yields 5 cards in order', () {
    final p = selectRecap(figs())!;
    expect(p.tone, RecapTone.good);
    expect(kinds(p), RecapCardKind.values);
  });

  test('hard month: spend over income or over budget', () {
    expect(isHardMonth(figs(spend: 10001)), isTrue);
    expect(isHardMonth(figs(over: true)), isTrue);
    expect(isHardMonth(figs(spend: 10000)), isFalse);
  });

  test('hard month never selects best-month copy keys', () {
    final p = selectRecap(figs(over: true, saved: 9000, prevBest: 100))!;
    expect(p.tone, RecapTone.hard);
    expect(
      p.cards.map((c) => c.copyKey),
      isNot(contains(RecapCopyKey.savedBest)),
    );
    for (final c in p.cards) {
      expect(c.copyKey.name, endsWith('Hard'));
    }
  });

  test('good month: best key only when beating previous best', () {
    RecapCopyKey saved(RecapFigures f) => selectRecap(f)!.cards.first.copyKey;
    expect(saved(figs(prevBest: 3000)), RecapCopyKey.savedBest);
    expect(saved(figs(prevBest: 4000)), RecapCopyKey.savedGood);
    expect(saved(figs()), RecapCopyKey.savedGood);
  });

  test('cards dropped when data missing', () {
    expect(
      kinds(selectRecap(figs(saved: null))!),
      isNot(contains(RecapCardKind.saved)),
    );
    expect(
      kinds(selectRecap(figs(income: 0, saved: 0, spend: 0))!),
      isNot(contains(RecapCardKind.saved)),
    );
    expect(
      kinds(selectRecap(figs(merchant: null))!),
      isNot(contains(RecapCardKind.topMerchant)),
    );
    expect(
      kinds(selectRecap(figs(merchant: ''))!),
      isNot(contains(RecapCardKind.topMerchant)),
    );
    expect(
      kinds(selectRecap(figs(visits: 2))!),
      isNot(contains(RecapCardKind.topMerchant)),
    );
    expect(
      kinds(selectRecap(figs(weekday: null))!),
      isNot(contains(RecapCardKind.quietestDay)),
    );
    expect(
      kinds(selectRecap(figs(weekday: 8))!),
      isNot(contains(RecapCardKind.quietestDay)),
    );
    expect(
      kinds(selectRecap(figs(cat: null))!),
      isNot(contains(RecapCardKind.categoryChange)),
    );
    expect(
      kinds(selectRecap(figs(catBps: null))!),
      isNot(contains(RecapCardKind.categoryChange)),
    );
    expect(
      kinds(selectRecap(figs(goals: null))!),
      isNot(contains(RecapCardKind.goals)),
    );
    expect(
      kinds(selectRecap(figs(goals: 0))!),
      isNot(contains(RecapCardKind.goals)),
    );
  });

  test('only qualifying data: empty card list is allowed', () {
    final p = selectRecap(
      figs(saved: null, merchant: null, weekday: null, cat: null, goals: null),
    )!;
    expect(p.cards, isEmpty);
  });

  test('currency mix throws; same input same output', () {
    expect(
      () => selectRecap(
        RecapFigures(
          income: m(1),
          netSpend: m(1),
          overBudget: false,
          daysWithData: 20,
          goalEntriesTotal: Money(Currency.of('USD'), 5),
        ),
      ),
      throwsArgumentError,
    );
    expect(kinds(selectRecap(figs())!), kinds(selectRecap(figs())!));
  });
}
