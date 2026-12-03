// T-385 fix M-1: an ATM fee stated as included in the amount is not a second
// transaction. Real bundled registry; synthetic message.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/ingestion/data/ingest_factory.dart';
import 'package:zaghlol/features/ingestion/domain/ingest_types.dart';
import 'package:zaghlol/ingestion/bundled_registry.dart';
import 'package:zaghlol_parsing/zaghlol_parsing.dart' hide CategorySource;

import '../features/ingestion/support/ingest_harness.dart';

const String _included =
    'NBE: ATM withdrawal EGP 1005.00 incl. fee EGP 5.00 with card **4567. '
    'Avl Bal EGP 5000.00';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final base = File('assets/guard/guard_base.json').readAsBytesSync();

  test(
    'included ATM fee: one transaction, no fee row, spend = amount',
    () async {
      final registry = await preloadBundledRegistry();
      final w = await IngestWorld.open();
      addTearDown(w.close);
      final rx = DateTime.utc(2026, 10, 23, 8).millisecondsSinceEpoch;
      final use = buildIngestRawMessages(
        w.db,
        pipeline: ParsingPipeline(registry),
        guardBase: BytesGuardBase(base),
        newId: w.newId,
        clock: () => DateTime.fromMillisecondsSinceEpoch(rx, isUtc: true),
        zone: const FixedLocalZone(zoneOffsetMin),
        diag: w.diag,
        events: w.bus,
      );
      final result = await use([sms('x', _included, source: 'NBE', rx: rx)]);
      expect(result.outcomes['x'], isA<IngestInserted>());
      final txns = await w.txns();
      expect(txns, hasLength(1));
      expect(txns.single['direction'], isNot('fee'));
      expect(txns.single['amount_minor'], 100500);
    },
  );
}
