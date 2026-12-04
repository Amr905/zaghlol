// T-393: the strip's read: soonest due within 7 days, hidden when the
// forecast is switched off.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/forecast/domain/forecast_view.dart';
import 'package:zaghlol/features/forecast/data/forecast_providers.dart';
import 'package:zaghlol/features/home/application/home_plan_providers.dart';
import 'package:zaghlol/features/insights/domain/overview_models.dart';
import 'package:zaghlol/features/streak/data/streak_providers.dart';
import 'package:zaghlol/features/insights/presentation/v2/overview_providers.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

class _Today extends TodayNotifier {
  @override
  CivilDate build() => CivilDate(2026, 11, 10);
}

final _egp = Currency.of('EGP');

UpcomingDue _due(String id, int day) => UpcomingDue(
  itemId: id,
  name: id,
  kind: 'bill',
  date: CivilDate(2026, 11, day),
  amount: Money(_egp, 125000),
);

ProviderContainer _make(List<UpcomingDue> dues, ForecastOutcome outcome) {
  final c = ProviderContainer(
    overrides: [
      todayProvider.overrideWith(_Today.new),
      primaryCurrencyProvider.overrideWith((ref) => Stream.value(_egp)),
      upcomingDuesProvider.overrideWith((ref, code) async => dues),
      forecastProvider.overrideWith((ref, key) async => outcome),
    ],
  );
  addTearDown(c.dispose);
  // Keep the chain alive while the test awaits it.
  c.listen(homeNextDueProvider, (_, _) {});
  return c;
}

void main() {
  const ready = ForecastEmpty(ForecastEmptyReason.nothingComing);

  test('the soonest due within 7 days', () async {
    final c = _make([_due('b', 15), _due('a', 12)], ready);
    expect((await c.read(homeNextDueProvider.future))?.itemId, 'a');
  });

  test('a due 7 days away shows, 8 days away does not', () async {
    expect(
      (await _make([_due('a', 17)], ready).read(homeNextDueProvider.future)),
      isNotNull,
    );
    expect(
      (await _make([_due('a', 18)], ready).read(homeNextDueProvider.future)),
      isNull,
    );
  });

  test('nothing due: null', () async {
    expect(await _make([], ready).read(homeNextDueProvider.future), isNull);
  });

  test('forecast switched off hides the strip', () async {
    final c = ProviderContainer(
      overrides: [
        todayProvider.overrideWith(_Today.new),
        primaryCurrencyProvider.overrideWith((ref) => Stream.value(_egp)),
        upcomingDuesProvider.overrideWith((ref, code) async => [_due('a', 12)]),
        forecastEnabledProvider.overrideWithValue(false),
        // Would throw if the strip computed the forecast anyway.
        forecastProvider.overrideWith((ref, key) => throw StateError('no')),
      ],
    );
    addTearDown(c.dispose);
    expect(await c.read(homeNextDueProvider.future), isNull);
  });

  test('FU-519: "Show my streak" off: the streak card has no data', () async {
    final c = ProviderContainer(
      overrides: [
        streakEnabledProvider.overrideWithValue(true),
        streakShowProvider.overrideWith((ref) => Stream.value(false)),
      ],
    );
    addTearDown(c.dispose);
    c.listen(homeStreakProvider, (_, _) {});
    expect(await c.read(homeStreakProvider.future), isNull);
  });
}
