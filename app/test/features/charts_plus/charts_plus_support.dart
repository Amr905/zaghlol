// T-421 support: one synthetic database for the CHARTS-PLUS verification
// (flows, accessibility, benchmarks) and a harness that mounts the real
// screens on it. Synthetic data only; money is integer minor units.
//
// The story (payday 25, today 6 Dec 2026, so the cycle shown is "December",
// 25 Nov - 24 Dec, 12 days in; every compared period is cut to 12 days):
//
//   shown (25 Nov - 6 Dec)   dining 800.00 (3 rows: Talabat 2, Cilantro 1)
//                            bills 1,300.00 (Telecom) groceries 600.00 (2)
//   previous (25 Oct-5 Nov)  dining 500.00 bills 900.00 groceries 400.00
//   average of 3 (cut)       dining 400.00 bills 1,000.00 groceries 400.00
//   same last year           dining 150.00 (data starts 20 Nov 2025)
//
// Changed most: previous -> Bills (+400), 3-month average -> Dining (+400),
// last year -> Bills (+1,300).

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/db/app_database.dart';
import 'package:zaghlol/core/ui/z_money_text.dart';
import 'package:zaghlol/core/db/app_database_providers.dart';
import 'package:zaghlol/core/l10n/digits_mode.dart';
import 'package:zaghlol/core/l10n/locale_providers.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/settings/settings_keys.dart' show DigitsPref;
import 'package:zaghlol/core/settings/settings_providers.dart';
import 'package:zaghlol/core/theme/app_theme.dart';
import 'package:zaghlol/features/budget/application/budget_providers.dart';
import 'package:zaghlol/features/gold/application/gating.dart';
import 'package:zaghlol/features/ingestion/data/device_local_zone.dart';
import 'package:zaghlol/features/insights/data/chart_providers.dart';
import 'package:zaghlol/features/mascot/presentation/zaghlol_avatar.dart';
import 'package:zaghlol/features/transactions/data/transactions_providers.dart'
    show clockProvider;
import 'package:zaghlol_domain/zaghlol_domain.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../core/db/financial_fixtures.dart';

const arLocale = Locale('ar', 'EG');
const enLocale = Locale('en');

final CivilDate today = CivilDate(2026, 12, 6);

int at(int y, int m, int d, [int h = 10]) =>
    DateTime.utc(y, m, d, h).millisecondsSinceEpoch;

int pounds(int p) => p * 100;

class FixedToday extends TodayNotifier {
  @override
  CivilDate build() => today;
}

class StillMascotNotifier extends ReduceMotionNotifier {
  @override
  bool build() => true;
}

/// One expense row; [direction] and [status] default to a counted spend.
Future<void> addTxn(
  AppDatabase db,
  String id,
  int amountMinor,
  int whenMs, {
  String account = 'acc1',
  String currency = 'EGP',
  String? category,
  String? merchant,
  String direction = 'expense',
}) => db.customStatement(
  'INSERT INTO transactions (id, account_id, source, direction, '
  'amount_minor, currency, occurred_at, occurred_tz_offset_min, '
  'merchant_raw, merchant_norm, category_id, is_internal, category_source, '
  'created_at, updated_at) '
  "VALUES (?, ?, 'manual', ?, ?, ?, ?, 120, ?, ?, ?, 0, 'none', 0, 0)",
  [
    id,
    account,
    direction,
    amountMinor,
    currency,
    whenMs,
    merchant,
    merchant?.toLowerCase(),
    category,
  ],
);

Future<void> addCategory(
  AppDatabase db,
  String id,
  String en,
  String ar, {
  String bucket = 'wants',
}) => db
    .into(db.categories)
    .insert(
      CategoriesCompanion.insert(
        id: id,
        nameAr: ar,
        nameEn: en,
        icon: 'x',
        color: '#0F7A55',
        bucket: bucket,
        sort: 0,
        isCustom: const Value(1),
      ),
    );

/// The database of the story above.
Future<void> seedStory(AppDatabase db) async {
  await db.into(db.accounts).insert(account('acc1'));
  await addCategory(db, 'dining', 'Dining out', 'الأكل بره');
  await addCategory(db, 'bills', 'Bills', 'فواتير', bucket: 'obligations');
  await addCategory(db, 'groc', 'Groceries', 'السوبر ماركت', bucket: 'needs');
  // Shown cycle (25 Nov - 6 Dec 2026).
  await addTxn(
    db,
    'd1',
    30000,
    at(2026, 11, 26),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'd2',
    30000,
    at(2026, 11, 30),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'd3',
    20000,
    at(2026, 12, 2),
    category: 'dining',
    merchant: 'Cilantro',
  );
  await addTxn(
    db,
    'b1',
    130000,
    at(2026, 12, 1),
    category: 'bills',
    merchant: 'Telecom',
  );
  await addTxn(
    db,
    'g1',
    50000,
    at(2026, 12, 3),
    category: 'groc',
    merchant: 'Carrefour',
  );
  await addTxn(
    db,
    'g2',
    10000,
    at(2026, 12, 4),
    category: 'groc',
    merchant: 'Carrefour',
  );
  // Previous cycle: 25 Oct - 5 Nov (the same 12 days) and the rest of it.
  await addTxn(
    db,
    'p1',
    25000,
    at(2026, 10, 27),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'p2',
    25000,
    at(2026, 11, 2),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'p3',
    90000,
    at(2026, 11, 5),
    category: 'bills',
    merchant: 'Telecom',
  );
  await addTxn(
    db,
    'p4',
    40000,
    at(2026, 10, 30),
    category: 'groc',
    merchant: 'Carrefour',
  );
  await addTxn(
    db,
    'p5',
    30000,
    at(2026, 11, 10),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'p6',
    10000,
    at(2026, 11, 20),
    category: 'dining',
    merchant: 'Cilantro',
  );
  await addTxn(
    db,
    'p7',
    20000,
    at(2026, 11, 15),
    category: 'groc',
    merchant: 'Carrefour',
  );
  // October cycle: 25 Sep - 6 Oct counts (cut), 15 Oct does not.
  await addTxn(
    db,
    'o1',
    40000,
    at(2026, 9, 28),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    'o2',
    100000,
    at(2026, 10, 3),
    category: 'bills',
    merchant: 'Telecom',
  );
  await addTxn(
    db,
    'o3',
    20000,
    at(2026, 9, 30),
    category: 'groc',
    merchant: 'Carrefour',
  );
  await addTxn(
    db,
    'o4',
    10000,
    at(2026, 10, 15),
    category: 'dining',
    merchant: 'Talabat',
  );
  // September cycle: 25 Aug - 5 Sep counts, 15 Sep does not.
  await addTxn(
    db,
    's1',
    30000,
    at(2026, 8, 28),
    category: 'dining',
    merchant: 'Talabat',
  );
  await addTxn(
    db,
    's2',
    110000,
    at(2026, 9, 2),
    category: 'bills',
    merchant: 'Telecom',
  );
  await addTxn(
    db,
    's3',
    60000,
    at(2026, 9, 1),
    category: 'groc',
    merchant: 'Carrefour',
  );
  await addTxn(
    db,
    's4',
    5000,
    at(2026, 9, 15),
    category: 'dining',
    merchant: 'Talabat',
  );
  // Last year: the first row (20 Nov 2025) and one in the compared days.
  await addTxn(
    db,
    'y0',
    5000,
    at(2025, 11, 20),
    category: 'groc',
    merchant: 'Carrefour',
  );
  await addTxn(
    db,
    'y1',
    15000,
    at(2025, 11, 28),
    category: 'dining',
    merchant: 'Talabat',
  );
}

/// Providers for the real screens on [db]: the clock, the payday, the gate and
/// the digits. Everything else is the app's real wiring.
List<Override> realOverrides(
  AppDatabase db, {
  bool gate = true,
  bool hidden = false,
  List<Override> extra = const [],
}) => [
  appDatabaseProvider.overrideWith((ref) async => db),
  clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 6, 10)),
  localZoneProvider.overrideWithValue(const FixedLocalZone(120)),
  todayProvider.overrideWith(FixedToday.new),
  paydayScheduleProvider.overrideWith((ref) async => PaydaySchedule.single(25)),
  chartsPlusEnabledProvider.overrideWithValue(gate),
  chartsOpenToFreeProvider.overrideWithValue(true),
  reduceMotionProvider.overrideWith(StillMascotNotifier.new),
  hideAmountsAppProvider.overrideWith((ref) => Stream.value(hidden)),
  digitsModeProvider.overrideWith(
    (ref, lang) => DigitsMode.resolve(DigitsPref.auto, lang),
  ),
  ...extra,
];

Widget realHarness(
  Widget child, {
  required AppDatabase db,
  Locale locale = enLocale,
  double scale = 1.0,
  bool dark = false,
  bool gate = true,
  bool hidden = false,
  List<Override> extra = const [],
}) => ProviderScope(
  overrides: realOverrides(db, gate: gate, hidden: hidden, extra: extra),
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ZaghlolTheme.light,
    darkTheme: ZaghlolTheme.dark,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: app!,
    ),
    home: Scaffold(body: child),
  ),
);

/// Lets real database futures finish and the frames that follow run. The
/// database is in this isolate, so a short real delay is enough.
Future<void> settleDb(WidgetTester t, {int rounds = 12}) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 15)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }
}

AppLocalizations l10n(WidgetTester t, [Type screen = Scaffold]) =>
    AppLocalizations.of(t.element(find.byType(Scaffold).first));

/// ASCII digits of [s]: Arabic-Indic digits mapped, everything else dropped
/// ("EGP 1,300" and "ج.م ١٬٣٠٠" both give "1300").
String digitsOf(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x30 && r <= 0x39) b.writeCharCode(r);
    if (r >= 0x660 && r <= 0x669) b.writeCharCode(r - 0x660 + 0x30);
  }
  return b.toString();
}

String textOf(WidgetTester t, Finder f) {
  final w = t.widget(f);
  if (w is Text) return w.data ?? w.textSpan!.toPlainText();
  if (w is ZMoneyText) return w.text;
  throw StateError('not a Text: $w');
}

/// All text under [root], joined.
String allTextUnder(WidgetTester t, Finder root) => [
  for (final e
      in find.descendant(of: root, matching: find.byType(Text)).evaluate())
    (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText() ?? '',
].join(' | ');
