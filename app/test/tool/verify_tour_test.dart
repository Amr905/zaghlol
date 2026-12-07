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
  int _n = 0;
  late String screen;

  AppLocalizations get l =>
      AppLocalizations.of(t.element(find.byType(Navigator).last));

  Future<void> settle([int rounds = 10]) async {
    for (var i = 0; i < rounds; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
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
    final ro = _shotKey.currentContext!.findRenderObject()!
        as RenderRepaintBoundary;
    await t.runAsync(() async {
      final image = await ro.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(outDir).createSync(recursive: true);
      File('$outDir/$file.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  Future<void> tapText(String text, {bool last = false}) async {
    final f = find.text(text);
    if (f.evaluate().isEmpty) {
      note('tap target "$text" not found');
      return;
    }
    final target = last ? f.last : f.first;
    await t.ensureVisible(target);
    await t.pump();
    await t.tap(target, warnIfMissed: false);
    await settle();
  }

  Future<bool> tapKey(String key, {bool quiet = false}) async {
    final f = find.byKey(ValueKey(key));
    if (f.evaluate().isEmpty) {
      if (!quiet) note('tap target key "$key" not found');
      return false;
    }
    await t.ensureVisible(f.first);
    await t.pump();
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
  final old = FlutterError.onError;
  FlutterError.onError = tour.errors.add;
  addTearDown(() => FlutterError.onError = old);
  await t.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: ProviderScope(
        overrides: [
          tabRootsProvider.overrideWithValue(wiredTabRoots),
          ...navigationWiringOverrides(rootNavigatorKey),
          ...realOverrides(story.db, hidden: hidden),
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

void main() {
  setUpAll(initDateFormatting);

  testWidgets('verify tour: ar light', skip: _skip != null, (t) async {
    final story = (await t.runAsync(buildStory))!;
    addTearDown(() => t.runAsync(story.world.close));
    for (final n in story.seedNotes) {
      // ignore: avoid_print
      print('SEED $n');
    }
    final tour = await pumpApp(t, story, variant: 'ar-light');
    tour.screen = 'S-10 Home (before goals)';
    await tour.shot('home-before-goals');
  });
}
