// QA round 3 (2026-12-03): D-97 / T-309 / T-376 convert a purchase (and now
// income and transfer legs) in a foreign currency on an EGP card at "today's
// daily rate". The price feed is quoted against USD (fx.base = "USD",
// PriceSymbols.FxBase), and the app's own ≈ view (FxTable.convertApprox)
// goes through that common base. The ingest rate lookup must find the same
// rate. Synthetic rates only.
//
// BUG-027 (fixed in the QA batch of 3 Dec): the ingest lookup found only a
// direct or inverse pair, so EUR, SAR, AED ... on an EGP card never got a
// daily-rate estimate.

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/db/daos/prices_dao.dart';
import 'package:zaghlol/features/ingestion/data/drift_ingest_store.dart';
import 'package:zaghlol/features/wealth/data/prices_repository.dart';
import 'package:zaghlol/features/wealth/domain/price_feed.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  late AppDatabase db;
  final usd = Currency.of('USD');
  final egp = Currency.of('EGP');
  final eur = Currency.of('EUR');
  final now = DateTime.utc(2026, 12, 3, 10).millisecondsSinceEpoch;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), validateSchema: false);
    // What a USD-based feed block stores: 1 USD = 50 EGP, 1 USD = 0.92 EUR.
    await PricesDao(db).replaceRates([
      (base: usd, quote: egp, rateE9: 50000000000, asOf: now),
      (base: usd, quote: eur, rateE9: 920000000, asOf: now),
    ]);
  });
  tearDown(() => db.close());

  test('control: USD on an EGP card finds the direct rate', () async {
    final r = await DriftIngestStore(db)
        .dailyRateE9(base: 'USD', quote: 'EGP', notBeforeMs: now - 1000);
    expect(r, 50000000000);
  });

  test('the ≈ view converts EUR to EGP through USD', () async {
    final prices = PricesRepository(
      db: db,
      clock: () => DateTime.fromMillisecondsSinceEpoch(now, isUtc: true),
    );
    final fx = await prices.fxTable();
    final out = fx.convertApprox(Money(eur, 10000), egp, nowMs: now);
    expect(out, isA<Approx>(), reason: 'the app has a path');
  });

  test('ingest finds a EUR -> EGP daily rate from the same rows', () async {
    final r = await DriftIngestStore(db)
        .dailyRateE9(base: 'EUR', quote: 'EGP', notBeforeMs: now - 1000);
    // 50 / 0.92 = 54.347826087 EGP per EUR.
    expect(r, isNotNull);
    expect(r, closeTo(54347826087, 2));
  });
}
