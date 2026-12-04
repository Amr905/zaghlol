// T-391: shared harness of the fees UI tests. No database: the fees
// providers are overridden with synthetic data (never a real message).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/fees/data/fees_providers.dart';
import 'package:zaghlol/features/fees/data/fees_repository.dart';
import 'package:zaghlol/features/fees/domain/fees_models.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../support/golden_matrix.dart';
import '../../support/hide_amounts_support.dart';
import '../insights/presentation/v2/v2_test_support.dart';

const en = Locale('en');
const ar = Locale('ar', 'EG');

FeeEntry entry(
  String type,
  int minor, {
  String? id,
  bool included = false,
  String? label,
  String code = 'EGP',
}) => FeeEntry(
  txnId: id ?? 't-$type-$minor',
  type: type,
  amount: Money(Currency.of(code), minor),
  occurredAt: DateTime(2026, 11, 3, 12),
  included: included,
  label: label,
);

/// 286 EGP: foreign-currency 110, six ATM withdrawals of 15, 14 transfer fees
/// and four wallet cash-outs (the mockup's figures, plan-05).
FeesSummary sampleSummary({Money? previous, bool oneType = false}) {
  final egp = Currency.of('EGP');
  final entries = oneType
      ? [for (var i = 0; i < 3; i++) entry('atm', 1500, id: 'a$i')]
      : [
          entry('fx', 11000, label: 'SYNTHSTORE.COM'),
          for (var i = 0; i < 6; i++) entry('atm', 1500, id: 'atm$i'),
          for (var i = 0; i < 14; i++)
            entry('transfer', 329, id: 'tr$i', included: i.isEven),
          for (var i = 0; i < 4; i++) entry('wallet', 1000, id: 'w$i'),
        ];
  return summarizeFees(egp, entries, previousTotal: previous);
}

/// Records the user's choices; reads are never used by the widgets under test.
class FakeFeesRepo implements FeesRepository {
  final calls = <String>[];
  bool fail = false;

  Future<bool> _rec(String c) async {
    calls.add(c);
    if (fail) throw StateError('boom');
    return true;
  }

  @override
  Future<bool> markAsFee(String txnId, String type) =>
      _rec('mark:$txnId:$type');
  @override
  Future<bool> unmarkFee(String txnId) => _rec('unmark:$txnId');
  @override
  Future<bool> setType(String txnId, String type) => _rec('type:$txnId:$type');
  @override
  Future<bool> removeNote(String txnId) => _rec('remove:$txnId');
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

List<Override> feeOverrides({
  FeesSummary? summary,
  List<Currency>? currencies,
  bool any = true,
  bool error = false,
  bool loading = false,
  bool withCharts = true,
  FakeFeesRepo? repo,
  Map<String, TxnFeeInfo?> info = const {},
}) {
  final s = summary ?? sampleSummary();
  return [
    if (withCharts) ...chartOverrides(),
    feesCurrenciesProvider.overrideWith((ref) async {
      if (loading) {
        return Future<List<Currency>>.delayed(const Duration(days: 1));
      }
      if (error) throw StateError('boom');
      return currencies ?? (s.isEmpty ? const [] : [s.currency]);
    }),
    feesSummaryProvider.overrideWith((ref, code) async {
      if (loading) return Future<FeesSummary>.delayed(const Duration(days: 1));
      if (error) throw StateError('boom');
      return s;
    }),
    anyFeeProvider.overrideWith((ref, code) async => any),
    txnFeeInfoProvider.overrideWith((ref, id) async => info[id]),
    if (repo != null) feesRepositoryProvider.overrideWith((ref) async => repo),
  ];
}

Future<void> pumpFees(
  WidgetTester tester,
  Widget child, {
  Locale locale = en,
  bool dark = false,
  double scale = 1.0,
  bool hidden = false,
  List<Override> overrides = const [],
  Size size = const Size(390, 1500),
}) async {
  await initDateFormatting();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final h = HideAmountsHarness(hidden: hidden);
  addTearDown(h.dispose);
  await tester.pumpWidget(
    harness(
      child,
      locale: locale,
      dark: dark,
      scale: scale,
      hideAmounts: h,
      overrides: overrides,
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> pumpVariant(
  WidgetTester tester,
  Widget child,
  GoldenVariant v, {
  bool hidden = false,
  List<Override> overrides = const [],
}) => pumpFees(
  tester,
  child,
  locale: v.locale,
  dark: v.dark,
  scale: v.textScale,
  hidden: hidden,
  overrides: overrides,
);

AppLocalizations l10n(WidgetTester t, [Type of = Scaffold]) =>
    AppLocalizations.of(t.element(find.byType(of).first));
