// Verify tour: the REAL app shell (wired tab roots, router, navigation
// wiring) on ONE real encrypted story database (verify_story.dart), driven by
// taps like a user. Writes PNGs (390x844 @2x, real fonts) and REPORT.md to
// build/verify_shots/. Records every Flutter error / overflow it meets; it
// never fails on them (the report is the output).
//
// Run: DESIGN_SHOTS=1 flutter test --tags design_shot test/tool/verify_tour_test.dart
@Tags(['design_shot'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/app/app_navigation.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/core/routing/app_router.dart';
import 'package:zaghlol/core/theme/app_theme.dart';

import '../features/charts_plus/charts_plus_support.dart' show realOverrides;

import 'package:zaghlol/core/db/db_key_providers.dart';
import 'package:zaghlol/core/ui/z_button.dart';
import 'package:zaghlol/features/backup/application/schedule_providers.dart'
    show backupExistsProvider;
import 'package:zaghlol/core/ui/z_segmented.dart';
import 'package:zaghlol/features/home/application/home_cards.dart';
import 'package:zaghlol/features/home/presentation/home_widgets.dart';
import 'package:zaghlol/features/insights/domain/chart_compare_periods.dart';
import 'package:zaghlol/features/insights/presentation/charts/chart_card.dart';

import '../support/real_fonts.dart';
import 'verify_story.dart';

const outDir = 'build/verify_shots';
final _skip = Platform.environment['DESIGN_SHOTS'] == null
    ? 'set DESIGN_SHOTS=1'
    : null;
final _shotKey = GlobalKey(debugLabel: 'verify-shot');

/// Findings collected across the tour (written to REPORT.md).
final findings = <String>[];
final shots = <String, List<String>>{}; // screen -> png names
final paths = <String, String>{}; // screen -> how reached

class Tour {
  Tour(this.t, this.story, this.variant);
  final WidgetTester t;
  final Story story;
  final String variant; // ar-light, en-light, ar-dark, ar-hidden
  final errors = <FlutterErrorDetails>[];
  FlutterExceptionHandler? oldOnError;
  int _n = 0;
  late String screen;

  AppLocalizations get l =>
      AppLocalizations.of(t.element(find.byType(Navigator).last));

  Future<void> settle([int rounds = 10]) async {
    for (var i = 0; i < rounds; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 120));
    }
    _drain();
  }

  void _drain() {
    Object? e;
    while ((e = t.takeException()) != null) {
      note('EXCEPTION: ${e.toString().split('\n').first}');
    }
    for (final d in errors) {
      final s = d.exceptionAsString().split('\n').first;
      note('FlutterError: $s (${d.library})');
    }
    errors.clear();
  }

  void note(String s) {
    final line = '[$variant] ${screenOr()}: $s';
    if (!findings.contains(line)) findings.add(line);
    // ignore: avoid_print
    print('FINDING $line');
  }

  String screenOr() {
    try {
      return screen;
    } on Object {
      return '?';
    }
  }

  Future<void> shot(String name, {bool full = true}) async {
    final images = <Image>[];
    void walk(Element e) {
      if (e.widget is Image) images.add(e.widget as Image);
      e.visitChildren(walk);
    }

    t.binding.rootElement!.visitChildren(walk);
    await t.runAsync(() async {
      for (final i in images) {
        try {
          await precacheImage(i.image, t.element(find.byType(Navigator).first));
        } on Object {
          // ignore
        }
      }
    });
    await t.pump(const Duration(milliseconds: 50));
    final file = '${(++_n).toString().padLeft(2, '0')}-$name-$variant';
    await _write(file);
    shots.putIfAbsent(screen, () => []).add('$file.png');
    if (!full) return;
    // Long screens: grow the surface to the content and shoot again.
    final extent = _scrollExtent();
    if (extent > 40) {
      final h = (844 + extent).clamp(844, 5200).toDouble();
      t.view.physicalSize = Size(390, h);
      await settle(3);
      await _write('$file-full');
      shots[screen]!.add('$file-full.png');
      t.view.physicalSize = const Size(390, 844);
      await settle(3);
    }
  }

  double _scrollExtent() {
    var best = 0.0;
    for (final e in find.byType(Scrollable).hitTestable().evaluate()) {
      final s = (e as StatefulElement).state as ScrollableState;
      final p = s.position;
      if (p.axis != Axis.vertical || !p.hasContentDimensions) continue;
      if (p.maxScrollExtent > best) best = p.maxScrollExtent;
    }
    return best;
  }

  Future<void> _write(String file) async {
    final ro =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await t.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(outDir).createSync(recursive: true);
      File('$outDir/$file.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  /// Scrolls the biggest vertical scrollable on screen until [f] is built.
  Future<bool> reveal(Finder f) async {
    if (f.evaluate().isNotEmpty) return true;
    for (final dir in [-350.0, 350.0]) {
      for (var i = 0; i < 25 && f.evaluate().isEmpty; i++) {
        final sc = _mainScrollable();
        if (sc == null) return false;
        final before = sc.position.pixels;
        await t.drag(
          find.byWidget(sc.widget),
          Offset(0, dir),
          warnIfMissed: false,
        );
        await settle(2);
        if (sc.position.pixels == before) break;
      }
      if (f.evaluate().isNotEmpty) return true;
    }
    return f.evaluate().isNotEmpty;
  }

  ScrollableState? _mainScrollable() {
    ScrollableState? best;
    var bestH = 0.0;
    for (final e in find.byType(Scrollable).hitTestable().evaluate()) {
      final st = (e as StatefulElement).state as ScrollableState;
      if (st.position.axis != Axis.vertical) continue;
      final box = e.renderObject as RenderBox?;
      final h = box?.size.height ?? 0;
      if (h > bestH) {
        bestH = h;
        best = st;
      }
    }
    return best;
  }

  /// The shell's bottom bar and Add button cover the last ~130 dp: scroll a
  /// target out from under them before tapping it.
  Future<void> clearOfBar(Finder f) async {
    final y = t.getCenter(f).dy;
    final limit = t.view.physicalSize.height / t.view.devicePixelRatio - 140;
    if (y > limit) {
      final sc = _mainScrollable();
      if (sc != null) {
        await t.drag(
          find.byWidget(sc.widget),
          Offset(0, -(y - limit + 60)),
          warnIfMissed: false,
        );
        await settle(2);
      }
    }
  }

  Future<void> tapText(String text, {bool last = false}) async {
    final f = find.text(text);
    await reveal(f);
    if (f.evaluate().isEmpty) {
      note('tap target "$text" not found');
      return;
    }
    final target = last ? f.last : f.first;
    await t.ensureVisible(target);
    await t.pump();
    await clearOfBar(target);
    await t.tap(target, warnIfMissed: false);
    await settle();
  }

  Future<bool> tapKey(String key, {bool quiet = false}) async {
    final f = find.byKey(ValueKey(key));
    await reveal(f);
    if (f.evaluate().isEmpty) {
      if (!quiet) note('tap target key "$key" not found');
      return false;
    }
    await t.ensureVisible(f.first);
    await t.pump();
    await clearOfBar(f.first);
    await t.tap(f.first, warnIfMissed: false);
    await settle();
    return true;
  }

  Future<void> back() async {
    final nav = t.state<NavigatorState>(find.byType(Navigator).last);
    await nav.maybePop();
    await settle();
  }

  Future<void> tab(int i) async {
    final labels = [
      l.commonNavHome,
      l.commonNavInsights,
      l.commonNavMoney,
      l.commonNavZaghlol,
    ];
    await t.tap(find.text(labels[i]).last, warnIfMissed: false);
    await settle();
  }
}

Future<Tour> pumpApp(
  WidgetTester t,
  Story story, {
  required String variant,
  Locale locale = const Locale('ar', 'EG'),
  bool dark = false,
  bool hidden = false,
}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final tour = Tour(t, story, variant);
  tour.oldOnError = FlutterError.onError;
  FlutterError.onError = tour.errors.add;
  await t.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: ProviderScope(
        overrides: [
          tabRootsProvider.overrideWithValue(wiredTabRoots),
          ...navigationWiringOverrides(rootNavigatorKey),
          ...realOverrides(story.db, hidden: hidden),
          // Infra seams only (no platform here): the database folder and the
          // cloud backup state ("no backup yet").
          dbDirectoryProvider.overrideWithValue(
            Directory.systemTemp.createTempSync('verify_db_dir'),
          ),
          backupExistsProvider.overrideWith((ref) async => false),
        ],
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ZaghlolTheme.light,
            darkTheme: ZaghlolTheme.dark,
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            routerConfig: ref.watch(appRouterProvider),
          ),
        ),
      ),
    ),
  );
  await tour.settle(20);
  return tour;
}

// ------------------------------------------------------------- checks

final _arLetters = RegExp('[؀-ۿ]');
final _arDigits = RegExp('[٠-٩]');
final _westDigits = RegExp('[0-9]');
final _rawKey = RegExp(r'^[a-z]+[A-Z][A-Za-z0-9]+$');
const _seededArabic = [
  'خير زمان',
  'كشري التحرير',
  'كهرباء القاهرة',
  'فكهاني الحي',
  'إيجار الشقة',
  'عربية جديدة',
  'دهب الشبكة',
];

extension on Tour {
  List<String> texts() => [
    for (final e in find.byType(RichText).evaluate())
      (e.widget as RichText).text.toPlainText(),
  ];

  /// Language / digit / raw-key / placeholder checks over what is on screen.
  void scan() {
    final ar = variant.startsWith('ar');
    for (final raw in texts()) {
      final s = raw.trim();
      if (s.isEmpty) continue;
      if (_rawKey.hasMatch(s) && s.length > 8) note('raw key? "$s"');
      if (s.contains('{') || s.contains('}')) note('placeholder? "$s"');
      if (s.contains('null') ||
          s.contains('NaN') ||
          s.contains('Instance of')) {
        note('suspicious text "$s"');
      }
      if (ar) {
        if (_arLetters.hasMatch(s) && _westDigits.hasMatch(s)) {
          // Card numbers (•••• 1234) and ISO codes are written Western.
          final stripped = s
              .replaceAll(RegExp(r'[0-9]{4}\b'), '')
              .replaceAll(RegExp(r'[A-Z]{3}'), '');
          if (_westDigits.hasMatch(stripped)) {
            note('Western digits on an Arabic screen: "$s"');
          }
        }
      } else {
        var t = s;
        for (final m in _seededArabic) {
          t = t.replaceAll(m, '');
        }
        if (_arLetters.hasMatch(t))
          note('Arabic text on an English screen: "$s"');
        if (_arDigits.hasMatch(s))
          note('Arabic-Indic digits on an English screen: "$s"');
      }
    }
  }

  /// Is [minor] (EGP, 2 decimals) shown anywhere ("1,234.50" or "١٬٢٣٤" ...)?
  bool showsAmount(int minor) {
    final full = '$minor';
    final whole = '${minor ~/ 100}';
    final noCents = minor % 100 == 0;
    for (final s in texts()) {
      final d = digitsOnly(s);
      if (d.contains(full) ||
          (noCents &&
              RegExp('(^|\\D)$whole(\\D|\$)').hasMatch(
                asciiDigits(s).replaceAll(',', '').replaceAll('٬', ''),
              ))) {
        return true;
      }
    }
    return false;
  }

  void expectAmount(String what, int minor) {
    if (showsAmount(minor)) {
      note('OK $what = ${fmt(minor)} shown');
    } else {
      note(
        'MISMATCH $what: expected ${fmt(minor)} (from the seed), not on screen',
      );
    }
  }

  bool has(String text) => find.textContaining(text).evaluate().isNotEmpty;
}

String fmt(int minor) =>
    '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';

String asciiDigits(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    if (r >= 0x660 && r <= 0x669) {
      b.writeCharCode(r - 0x660 + 0x30);
    } else if (r == 0x66B) {
      b.write('.');
    } else {
      b.writeCharCode(r);
    }
  }
  return b.toString();
}

String digitsOnly(String s) => asciiDigits(s).replaceAll(RegExp('[^0-9]'), '');

// ------------------------------------------------------------- tour steps

Future<void> step(
  Tour tour,
  String screen,
  Future<void> Function() body,
) async {
  tour.screen = screen;
  try {
    await body();
  } on Object catch (e, st) {
    tour.note(
      'STEP FAILED: ${e.toString().split('\n').first} '
      '@ ${st.toString().split('\n').take(2).join(' | ')}',
    );
  }
  tour._drain();
  await resetNav(tour);
}

/// Pops every pushed route (sheets, pages) back to the tab roots.
Future<void> resetNav(Tour tour) async {
  for (var i = 0; i < 8; i++) {
    var popped = false;
    for (final e
        in find
            .byType(Navigator, skipOffstage: false)
            .evaluate()
            .toList()
            .reversed) {
      final nav = (e as StatefulElement).state as NavigatorState;
      if (nav.canPop()) {
        nav.pop();
        popped = true;
        break;
      }
    }
    if (!popped) break;
    await tour.settle(3);
  }
}

Future<void> shotWith(Tour tour, String name, {bool full = true}) async {
  tour.scan();
  await tour.shot(name, full: full);
}

Future<void> openSettings(Tour tour) async {
  await tour.tab(0);
  await tour.t.tap(find.byType(HomeSettingsButton).first, warnIfMissed: false);
  await tour.settle();
}

Future<void> openInsightsTab(Tour tour, String label) async {
  await tour.tab(1);
  await tour.tapText(tour.l.insightsTabsCharts);
  await tour.tapText(label);
}

Future<void> openChart(Tour tour, String title) async {
  await openInsightsTab(tour, tour.l.insightsV2TabOverview);
  await tour.tapKey('charts-all-v2');
  final card = find.ancestor(
    of: find.text(title),
    matching: find.byType(ChartCard),
  );
  await tour.reveal(card);
  if (card.evaluate().isEmpty) {
    // The 12 classic charts sit one level deeper ("All charts (12)").
    await tour.tapKey('charts-all', quiet: true);
    final list = find.ancestor(
      of: find.byKey(const Key('charts-all')),
      matching: find.byType(Scrollable),
    );
    if (list.evaluate().isNotEmpty) {
      final sc = tour.t.state<ScrollableState>(list.first);
      for (var i = 0; i < 40 && card.evaluate().isEmpty; i++) {
        await tour.t.drag(
          find.byWidget(sc.widget),
          const Offset(0, -400),
          warnIfMissed: false,
        );
        await tour.settle(2);
      }
    }
  }
  if (card.evaluate().isEmpty) {
    tour.note('chart card "$title" not found on All charts');
    return;
  }
  final link = find.descendant(
    of: card.first,
    matching: find.byType(ExplainLink),
  );
  if (link.evaluate().isEmpty) {
    tour.note(
      'chart card "$title" has no Explain link (a "not enough data" '
      'card or locked?) - text: ${tour.allText(card.first)}',
    );
    return;
  }
  await tour.t.ensureVisible(link.first);
  await tour.t.tap(link.first, warnIfMissed: false);
  await tour.settle(14);
}

extension on Tour {
  String allText(Finder root) => [
    for (final e
        in find
            .descendant(of: root, matching: find.byType(RichText))
            .evaluate())
      (e.widget as RichText).text.toPlainText(),
  ].join(' | ');
}

Future<void> pickBasis(Tour tour, CompareBasis basis) async {
  final f = find.byType(ZSegmentedControl<CompareBasis>);
  if (f.evaluate().isEmpty) {
    tour.note('no compare control on this chart');
    return;
  }
  final control = tour.t.widget<ZSegmentedControl<CompareBasis>>(f.first);
  final seg = control.segments.where((s) => s.value == basis);
  if (seg.isEmpty) {
    tour.note('compare basis ${basis.name} not offered');
    return;
  }
  final label = find.descendant(
    of: f.first,
    matching: find.text(seg.first.label),
  );
  await tour.t.ensureVisible(label);
  await tour.t.tap(label, warnIfMissed: false);
  await tour.settle(10);
}

Future<void> ask(Tour tour, String q, String name) async {
  await tour.tab(3);
  final field = find.byType(TextField);
  if (field.evaluate().isEmpty) {
    tour.note('Ask has no text field');
    return;
  }
  await tour.t.enterText(field.last, q);
  await tour.settle(2);
  await tour.tapKey('ask-send');
  await tour.settle(16);
  await shotWith(tour, name);
}

// ------------------------------------------------------------- the tours

Future<void> homeShots(Tour tour, String prefix) async {
  await step(tour, 'S-10 Home', () async {
    await tour.tab(0);
    await shotWith(tour, '$prefix-home');
    for (final k in [
      'home-next-due',
      'home-streak',
      'home-recap-banner',
      'goal-question-card',
      'finish-setup-card',
    ]) {
      if (find.byKey(ValueKey(k)).evaluate().isEmpty) {
        tour.note('Home: "$k" not shown');
      }
    }
    if (!tour.has(tour.l.homeHeroAfterGoals('').trim().split(' ').first)) {
      // Rough check; the exact line has the days inside.
    }
  });
}

Future<void> fullTour(Tour tour, Story story) async {
  final l = tour.l;
  final s = story;
  final egpCycleDining = s.spend(sys('dining'), cycleStart, storyToday);

  await homeShots(tour, 'home');

  // Home next-due strip -> S-26.
  await step(tour, 'S-26 Days ahead (from Home strip)', () async {
    await tour.tab(0);
    if (await tour.tapKey('home-next-due')) {
      await shotWith(tour, 'forecast-from-home');
      if (!tour.has('WE Internet'))
        tour.note('S-26 does not list WE Internet (due 9 Dec)');
      if (!tour.has('إيجار الشقة') && !tour.has('Rent')) {
        tour.note('S-26 does not show the overdue rent (due 1 Dec, 8,000.00)');
      }
    }
  });
  await step(tour, 'S-10 Home streak -> prefs', () async {
    await tour.tab(0);
    if (await tour.tapKey('streak-open-prefs', quiet: true)) {
      await shotWith(tour, 'streak-tap');
    } else if (await tour.tapKey('home-streak')) {
      await shotWith(tour, 'streak-tap');
    }
  });

  // Money tab: goals block, S-47, S-48, S-49.
  await step(tour, 'S-40 Money (goals block)', () async {
    await tour.tab(2);
    await shotWith(tour, 'money');
    if (find.byKey(const Key('goals-block')).evaluate().isEmpty) {
      tour.note('goals block not on Money');
    }
  });
  await step(tour, 'S-47 Goals list', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await shotWith(tour, 'goals');
    tour.expectAmount('car goal saved', 600000);
    await tour.tapKey('goals-menu');
    await tour.tapText(l.moneyGoalsArchived, last: true);
    await shotWith(tour, 'goals-archived');
    if (!tour.has('Laptop')) tour.note('archived goal Laptop not listed');
  });
  await step(tour, 'S-48 Goal detail (money, history)', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapText('عربية جديدة');
    await shotWith(tour, 'goal-detail-car');
    tour.expectAmount('car goal saved', 600000);
    tour.expectAmount('car goal history entry', 200000);
  });
  await step(tour, 'S-48 Goal detail (gold)', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapText('دهب الشبكة');
    await shotWith(tour, 'goal-detail-gold');
  });
  await step(tour, 'S-48 Goal detail (archived)', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapKey('goals-menu');
    await tour.tapText(l.moneyGoalsArchived, last: true);
    await tour.tapText('Laptop');
    await shotWith(tour, 'goal-detail-archived');
  });
  await step(tour, 'S-49 Edit goal sheet', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapText('عربية جديدة');
    await tour.tapKey('goal-detail-edit');
    await shotWith(tour, 'goal-edit', full: false);
  });
  await step(tour, 'S-49 New goal sheet', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapKey('goals-add');
    await shotWith(tour, 'goal-new', full: false);
  });

  // S-12: put towards a goal, goal chip, fee line, mark as fee.
  Future<bool> openTxn(bool Function(String) match) async {
    await tour.tab(0);
    await tour.tapText(l.commonActionSeeAll);
    final f = find.byWidgetPredicate(
      (w) => w is RichText && match(w.text.toPlainText()),
    );
    if (!await tour.reveal(f)) {
      tour.note('transactions list: row not found');
      return false;
    }
    // The day header carries the day's total: the row is the last match.
    await tour.t.ensureVisible(f.last);
    await tour.t.tap(f.last, warnIfMissed: false);
    await tour.settle();
    return true;
  }

  bool isAmount(String s, String ascii) =>
      asciiDigits(s).replaceAll('٬', ',').contains(ascii);

  await step(tour, 'S-11 Transactions list', () async {
    await tour.tab(0);
    await tour.tapText(l.commonActionSeeAll);
    await shotWith(tour, 'txn-list');
  });
  await step(tour, 'S-12 Transaction detail (put towards a goal)', () async {
    if (!await openTxn((t) => isAmount(t, '1,000') && t.contains('-'))) return;
    await shotWith(tour, 'txn-detail-savings');
    if (await tour.tapKey('txn-goal-put')) {
      await shotWith(tour, 'txn-goal-put-sheet', full: false);
    }
  });
  await step(tour, 'S-12 Transaction detail (in a goal: chip)', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapText('عربية جديدة');
    final rows = find.byIcon(Icons.chevron_left);
    final row = find.textContaining(RegExp('٢٦ نوفمبر|26 Nov'));
    if (!await tour.reveal(row)) {
      tour.note(
        'goal history row of 26 Nov not found (rows: ${rows.evaluate().length})',
      );
      return;
    }
    await tour.t.tap(row.first, warnIfMissed: false);
    await tour.settle();
    await shotWith(tour, 'txn-detail-in-goal');
    if (find.byKey(const Key('txn-goal-chip')).evaluate().isEmpty) {
      tour.note('S-12 of a goal transaction shows no goal chip');
    }
  });
  await step(tour, 'S-12 Transaction detail (mark as fee)', () async {
    if (!await openTxn((t) => isAmount(t, '470'))) return;
    final more = find.byIcon(Icons.more_horiz);
    if (more.evaluate().isEmpty) {
      tour.note('S-12 has no "more" menu');
      return;
    }
    await tour.t.tap(more.last, warnIfMissed: false);
    await tour.settle(4);
    await shotWith(tour, 'txn-more-menu', full: false);
    if (!tour.has(l.transactionsDetailFeeMark)) {
      tour.note('"Mark as a fee" missing from the S-12 menu of an expense');
      return;
    }
    await tour.tapText(l.transactionsDetailFeeMark);
    await shotWith(tour, 'txn-mark-fee-sheet', full: false);
  });
  for (final (amt, name) in [
    ('2,005', 'txn-detail-atm-included-fee'),
    ('7.5', 'txn-detail-fee-row'),
  ]) {
    await step(tour, 'S-12 Transaction detail ($name)', () async {
      if (!await openTxn((t) => isAmount(t, amt))) return;
      await shotWith(tour, name);
      if (find.byKey(const Key('txn-fee-section')).evaluate().isEmpty) {
        tour.note('$name: no fee section on S-12');
      }
    });
  }

  // Insights: Overview (coming up, fees card, where it went), forecast, fees.
  await step(tour, 'S-20 Insights Overview', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    await shotWith(tour, 'insights-overview');
  });
  await step(tour, 'S-26 Days ahead (from Overview Coming up)', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    if (await tour.tapKey('forecast-link')) {
      await shotWith(tour, 'forecast-from-overview');
    }
  });
  await step(tour, 'S-26 Days ahead (from Bills)', () async {
    await tour.tab(1);
    await tour.tapText(l.insightsTabsBills);
    await shotWith(tour, 'bills');
    final b = find.byWidgetPredicate(
      (w) =>
          (w is TextButton || w is OutlinedButton || w is FilledButton) &&
          w.toString().isNotEmpty,
    );
    final label = find.textContaining(l.insightsForecastTitle);
    if (label.evaluate().isEmpty) {
      tour.note(
        'Bills: no "${l.insightsForecastTitle}" entry (buttons: ${b.evaluate().length})',
      );
      return;
    }
    await tour.t.tap(label.first, warnIfMissed: false);
    await tour.settle();
    await shotWith(tour, 'forecast-from-bills');
  });
  await step(tour, 'S-27 Fees radar', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    if (await tour.tapKey('fees-card')) {
      await shotWith(tour, 'fees-radar');
      // 7.50 fee row (29 Nov) + 5.00 included in the ATM withdrawal (2 Dec).
      tour.expectAmount('fees radar total', 1250);
    }
  });
  await step(
    tour,
    'S-29 Category page (from Overview "where it went")',
    () async {
      await openInsightsTab(tour, l.insightsV2TabOverview);
      if (await tour.tapKey('cat-bar-${sys('groceries')}')) {
        await shotWith(tour, 'catpage-from-overview');
        tour.expectAmount(
          'S-29 groceries spent',
          s.spend(sys('groceries'), cycleStart, storyToday).sum,
        );
      }
    },
  );
  await step(tour, 'S-29 Category page (from Categories tab)', () async {
    await openInsightsTab(tour, l.insightsV2TabCategories);
    await shotWith(tour, 'categories-tab');
    if (await tour.tapKey('cats-row-${sys('dining')}')) {
      await shotWith(tour, 'catpage-dining');
      tour.expectAmount('S-29 dining spent', egpCycleDining.sum);
      tour.expectAmount(
        'S-29 dining average',
        egpCycleDining.sum ~/ egpCycleDining.count,
      );
      final budgetLeft = 300000 - egpCycleDining.sum;
      tour.expectAmount('S-29 dining left in budget', budgetLeft);
    }
  });
  await step(tour, 'S-29 Category page (no budget: Shopping)', () async {
    await openInsightsTab(tour, l.insightsV2TabCategories);
    if (await tour.tapKey('cats-row-${sys('shopping')}')) {
      await shotWith(tour, 'catpage-shopping');
      final sh = s.spend(sys('shopping'), cycleStart, storyToday);
      tour.expectAmount('S-29 shopping spent', sh.sum);
      if (!tour.has('USD')) {
        tour.note(
          'S-29 shopping: no "other currency" USD row (45.00 USD Amazon US on 2 Dec)',
        );
      }
    }
  });
  await step(tour, 'S-28 Recaps list + viewer + share', () async {
    await openInsightsTab(tour, l.insightsV2TabTrends);
    await shotWith(tour, 'trends');
    if (!await tour.tapKey('recaps-row', quiet: true)) {
      tour.note(
        'Trends tab has no "monthly recaps" row (UX §11.2 puts it '
        'at the foot of Trends); trying Overview -> All charts',
      );
      await resetNav(tour);
      await openInsightsTab(tour, l.insightsV2TabOverview);
      await tour.tapKey('charts-all-v2');
      if (!await tour.tapKey('recaps-row')) return;
    }
    await shotWith(tour, 'recaps-list');
    final rows = find.byType(ListTile);
    if (rows.evaluate().isNotEmpty) {
      await tour.t.tap(rows.first, warnIfMissed: false);
    } else {
      await tour.t.tapAt(const Offset(195, 200));
    }
    await tour.settle(8);
    for (var i = 0; i < 6; i++) {
      await shotWith(tour, 'recap-card$i', full: false);
      if (!await tour.tapKey('recap-zone-next', quiet: true)) break;
      await tour.settle(3);
    }
    if (await tour.tapKey('recap-share')) {
      await shotWith(tour, 'recap-share', full: false);
    }
  });

  // Charts plus: compare on S-21.
  for (final (chart, title) in [
    ('categories', l.insightsChartTitleCategories),
    ('places', l.insightsChartTitleMerchants),
    ('cards', l.insightsChartTitleCards),
  ]) {
    await step(tour, 'S-21 $chart compare', () async {
      await openChart(tour, title);
      await shotWith(tour, 'chart-$chart');
      for (final b in [
        CompareBasis.previous,
        CompareBasis.average,
        CompareBasis.lastYear,
      ]) {
        await pickBasis(tour, b);
        await shotWith(tour, 'chart-$chart-${b.name}');
      }
      // Tooltip: long-press a compare bar.
      final bars = find.byKey(const Key('compare-line'));
      if (bars.evaluate().isEmpty) tour.note('no Zaghlol compare line');
    });
  }
  await step(tour, 'S-21 Categories compare -> changed-most -> S-29', () async {
    await openChart(tour, l.insightsChartTitleCategories);
    await pickBasis(tour, CompareBasis.previous);
    final btn = find.descendant(
      of: find.byKey(const Key('compare-line')),
      matching: find.byType(ZButton),
    );
    if (btn.evaluate().isEmpty) {
      tour.note('compare line has no button');
      return;
    }
    await tour.t.ensureVisible(btn.first);
    await tour.t.tap(btn.first, warnIfMissed: false);
    await tour.settle(12);
    await shotWith(tour, 'catpage-from-compare');
  });
  await step(tour, 'S-21 chip -> Ask over the chart', () async {
    await openChart(tour, l.insightsChartTitleMerchants);
    final chip = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('chart-ask-'),
    );
    if (chip.evaluate().isEmpty) {
      tour.note('no question chips under the chart');
      return;
    }
    await tour.t.ensureVisible(chip.first);
    await tour.settle(2);
    await shotWith(tour, 'chart-chips', full: false);
    await tour.t.tap(chip.first, warnIfMissed: false);
    await tour.settle(16);
    await shotWith(tour, 'chart-ask-answer');
    await tour.back();
    await shotWith(tour, 'chart-after-ask-back', full: false);
  });
  await step(tour, 'S-21 "not enough data" card', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    await tour.tapKey('charts-all-v2');
    final thin = find.byKey(const Key('thin-progress'), skipOffstage: false);
    for (var i = 0; i < 30 && thin.hitTestable().evaluate().isEmpty; i++) {
      await tour.t.drag(
        find.byType(Scrollable).last,
        const Offset(0, -300),
        warnIfMissed: false,
      );
      await tour.settle(2);
    }
    if (thin.evaluate().isEmpty) {
      tour.note('no "not enough data" card on All charts');
    } else {
      await tour.t.ensureVisible(thin.first);
      await tour.settle(2);
    }
    await shotWith(tour, 'all-charts', full: true);
    await tour.tapKey('charts-all', quiet: true);
    await shotWith(tour, 'all-12-charts', full: true);
    final usd = find.text('USD');
    if (usd.evaluate().isNotEmpty) {
      await tour.t.tap(usd.first, warnIfMissed: false);
      await tour.settle(10);
      await shotWith(tour, 'all-12-charts-usd', full: true);
      if (find.byKey(const Key('thin-progress')).evaluate().isEmpty) {
        tour.note('USD charts (3 rows): no "not enough data" card either');
      }
    }
  });

  // Settings rows.
  await step(tour, 'S-70 Notifications settings', () async {
    await openSettings(tour);
    await tour.tapText(l.settingsMainNotifications);
    await shotWith(tour, 'notif-settings');
  });
  await step(tour, 'S-72 Preferences (streak switch)', () async {
    await openSettings(tour);
    await tour.tapText(l.settingsMainPreferences);
    await shotWith(tour, 'preferences');
    if (find
        .byKey(const Key('prefs-show-streak'), skipOffstage: false)
        .evaluate()
        .isEmpty) {
      tour.note('Preferences: no "Show my streak on Home" switch');
    }
  });

  // Ask answers.
  final ar = tour.variant.startsWith('ar');
  for (final (q, name) in [
    (
      ar
          ? 'فاضل كام على هدف عربية جديدة'
          : 'how much is left for my goal عربية جديدة',
      'ask-goal-left',
    ),
    (
      ar ? 'دفعت رسوم كام الشهر ده؟' : 'How much did I pay in fees this month?',
      'ask-fees',
    ),
    (
      ar ? 'أنهي يوم أضيق قبل القبض؟' : 'Which day is tightest before payday?',
      'ask-tightest',
    ),
    (ar ? 'ليه ماشي أسرع الشهر ده؟' : 'why am I spending faster', 'ask-pace'),
    (
      ar
          ? 'هيفضل معايا كام آخر الشهر؟'
          : 'how much will I have left at month end',
      'ask-month-end',
    ),
    (
      ar ? 'اكتر يوم صرفت فيه' : 'which day was my most expensive',
      'ask-top-day',
    ),
  ]) {
    await step(tour, 'S-50 Ask: $name', () => ask(tour, q, name));
  }
}

/// The main screens only (en light, ar dark).
Future<void> mainTour(Tour tour, Story story) async {
  final l = tour.l;
  await homeShots(tour, 'home');
  await step(tour, 'S-47 Goals list', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await shotWith(tour, 'goals');
  });
  await step(tour, 'S-48 Goal detail (money, history)', () async {
    await tour.tab(2);
    await tour.tapKey('goals-see-all');
    await tour.tapText('عربية جديدة');
    await shotWith(tour, 'goal-detail-car');
  });
  await step(tour, 'S-26 Days ahead (from Overview Coming up)', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    if (await tour.tapKey('forecast-link')) {
      await shotWith(tour, 'forecast-from-overview');
    }
  });
  await step(tour, 'S-27 Fees radar', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    if (await tour.tapKey('fees-card')) await shotWith(tour, 'fees-radar');
  });
  await step(tour, 'S-29 Category page (from Categories tab)', () async {
    await openInsightsTab(tour, l.insightsV2TabCategories);
    if (await tour.tapKey('cats-row-${sys('dining')}')) {
      await shotWith(tour, 'catpage-dining');
    }
  });
  await step(tour, 'S-21 categories compare', () async {
    await openChart(tour, l.insightsChartTitleCategories);
    await pickBasis(tour, CompareBasis.previous);
    await shotWith(tour, 'chart-categories-previous');
  });
  await step(tour, 'S-28 Recaps list + viewer + share', () async {
    await openInsightsTab(tour, l.insightsV2TabOverview);
    await tour.tapKey('charts-all-v2');
    if (!await tour.tapKey('recaps-row')) return;
    final rows = find.byType(ListTile);
    if (rows.evaluate().isNotEmpty) {
      await tour.t.tap(rows.first, warnIfMissed: false);
      await tour.settle(8);
    }
    await shotWith(tour, 'recap-card0', full: false);
  });
}

Future<void> hiddenTour(Tour tour, Story story) async {
  final l = tour.l;
  await homeShots(tour, 'home');
  await step(tour, 'S-29 Category page (from Categories tab)', () async {
    await openInsightsTab(tour, l.insightsV2TabCategories);
    if (await tour.tapKey('cats-row-${sys('dining')}')) {
      await shotWith(tour, 'catpage-dining');
      tour.expectHidden();
    }
  });
  await step(tour, 'S-21 categories compare', () async {
    await openChart(tour, l.insightsChartTitleCategories);
    await pickBasis(tour, CompareBasis.previous);
    await shotWith(tour, 'chart-categories-previous');
    tour.expectHidden();
  });
}

extension on Tour {
  /// With hide amounts on, no money figure may show.
  void expectHidden() {
    for (final s in texts()) {
      final a = asciiDigits(s);
      if (RegExp(r'\d[\d,٬]*\.\d\d').hasMatch(a) ||
          RegExp(r'\d{2,}[\d,٬]*\s*(ج\.م|EGP|USD)').hasMatch(a)) {
        note('amount visible with hide-amounts on: "$s"');
      }
    }
  }
}

Future<void> finish(WidgetTester t, Tour tour) async {
  tour._drain();
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await t.pump(const Duration(seconds: 2));
  t.takeException();
  FlutterError.onError = tour.oldOnError;
}

Future<void> writeReport() async {
  final b = StringBuffer()
    ..writeln('# Verify tour — raw findings')
    ..writeln()
    ..writeln('## Screens and shots')
    ..writeln();
  for (final e in shots.entries) {
    b.writeln('- **${e.key}**: ${e.value.join(', ')}');
  }
  b
    ..writeln()
    ..writeln('## Findings (automatic)')
    ..writeln();
  for (final f in findings) {
    b.writeln('- $f');
  }
  Directory(outDir).createSync(recursive: true);
  File('$outDir/RAW_FINDINGS.md').writeAsStringSync(b.toString());
}

Future<Story> story0(WidgetTester t) async {
  final story = (await t.runAsync(buildStory))!;
  for (final n in story.seedNotes) {
    // ignore: avoid_print
    print('SEED $n');
  }
  return story;
}

void main() {
  setUpAll(() async {
    await initDateFormatting();
    await loadRealFonts();
  });
  tearDownAll(writeReport);

  testWidgets('verify tour: ar light', skip: _skip != null, (t) async {
    final story = await story0(t);
    var tour = await pumpApp(t, story, variant: 'ar-light');
    // Phase 1: before any goal (the goal question and finish-setup card).
    await homeShots(tour, 'home-before-goals');
    final c = ProviderScope.containerOf(
      t.element(find.byType(Navigator).first),
    );
    await t.runAsync(() async {
      try {
        final cards = await c
            .read(homeCardsProvider(true).future)
            .timeout(const Duration(seconds: 10));
        tour.note(
          'homeCards: suggestion=${cards.suggestion?.kind} '
          'steps=${cards.steps} open=${cards.openSteps}',
        );
      } on Object catch (e) {
        tour.note(
          'homeCardsProvider failed: ${e.toString().split("\n").take(4).join(" ")}',
        );
      }
    });
    if (await tour.tapKey('finish-setup-card', quiet: true)) {
      // nothing: the card's buttons open the steps
    }
    await finish(t, tour);
    // Phase 2: the goals.
    await t.runAsync(() => addGoals(story));
    tour = await pumpApp(t, story, variant: 'ar-light');
    await fullTour(tour, story);
    await finish(t, tour);
    await t.runAsync(story.world.close);
  });

  testWidgets('verify tour: en light', skip: _skip != null, (t) async {
    final story = await story0(t);
    await t.runAsync(() => addGoals(story));
    final tour = await pumpApp(
      t,
      story,
      variant: 'en-light',
      locale: const Locale('en'),
    );
    await mainTour(tour, story);
    await finish(t, tour);
    await t.runAsync(story.world.close);
  });

  testWidgets('verify tour: ar dark', skip: _skip != null, (t) async {
    final story = await story0(t);
    await t.runAsync(() => addGoals(story));
    final tour = await pumpApp(t, story, variant: 'ar-dark', dark: true);
    await mainTour(tour, story);
    await finish(t, tour);
    await t.runAsync(story.world.close);
  });

  testWidgets('verify tour: ar hidden amounts', skip: _skip != null, (t) async {
    final story = await story0(t);
    await t.runAsync(() => addGoals(story));
    final tour = await pumpApp(t, story, variant: 'ar-hidden', hidden: true);
    await hiddenTour(tour, story);
    await finish(t, tour);
    await t.runAsync(story.world.close);
  });
}
