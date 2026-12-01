// T-311 (D-99): the entry points of the review: the Money tab banner, the
// Home tip and the scan results button. All hide at zero pending.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/accounts/presentation/review/account_review_entries.dart';

import 'review_host.dart';

const _ar = Locale('ar', 'EG');

Future<void> _pump(
  WidgetTester t,
  Widget child, {
  required int pending,
  Locale locale = const Locale('en'),
}) async {
  await t.binding.setSurfaceSize(const Size(390, 700));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    host(
      Scaffold(body: SingleChildScrollView(child: child)),
      actions: FakeActions(),
      items: [for (var i = 0; i < pending; i++) account('a$i')],
      locale: locale,
    ),
  );
  await t.pump();
  await t.pump(const Duration(milliseconds: 50));
}

void main() {
  group('Money tab banner', () {
    testWidgets('shows the count and opens the review (en)', (t) async {
      var opened = 0;
      await _pump(t, AccountReviewBanner(onOpen: () => opened++), pending: 3);
      expect(find.text('3 accounts and cards need a review'), findsOneWidget);
      await t.tap(find.text('Review'));
      expect(opened, 1);
    });

    testWidgets('Arabic digits and plural (ar)', (t) async {
      await _pump(t, const AccountReviewBanner(), pending: 3, locale: _ar);
      expect(find.textContaining('٣'), findsOneWidget);
    });

    testWidgets('hidden when nothing is pending', (t) async {
      await _pump(t, const AccountReviewBanner(), pending: 0);
      expect(find.byKey(const ValueKey('money-review-banner')), findsNothing);
    });
  });

  group('Home tip', () {
    testWidgets('shows while pending and opens the review', (t) async {
      var opened = 0;
      await _pump(t, AccountReviewHomeTip(onOpen: () => opened++), pending: 1);
      expect(find.byKey(const ValueKey('home-review-tip')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('home-review-tip-open')));
      expect(opened, 1);
    });

    testWidgets('gone when everything is reviewed', (t) async {
      await _pump(t, const AccountReviewHomeTip(), pending: 0);
      expect(find.byKey(const ValueKey('home-review-tip')), findsNothing);
    });

    testWidgets('copy is in Egyptian Arabic', (t) async {
      await _pump(t, const AccountReviewHomeTip(), pending: 1, locale: _ar);
      final l = AppLocalizations.of(t.element(find.byType(Scaffold)));
      expect(find.text(l.accountReviewHomeTip), findsOneWidget);
    });
  });
}
