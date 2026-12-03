// BUG-030 (QA 3 Dec): the review screen lives inside the shell, under the
// Add circle that is raised ZSpacing.addRaise (+ its ring) into the body
// (C-02). The list must end with ZSpacing.fabClearance so the last card,
// and its "Show original" row, can scroll clear of the Add.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/theme/z_tokens.dart';

import 'review_harness.dart';

void main() {
  testWidgets('scrolled to the end, the last card ends above the raised Add', (
    tester,
  ) async {
    await pumpReview(
      tester,
      reviewApp(
        actions: FakeActions(),
        queue: [...sampleCards, ...sampleCards],
      ),
      size: const Size(320, 570), // 640 dp screen minus the 64 dp bar + inset
    );
    await tester.pumpAndSettle();
    final list = find.byKey(const ValueKey('review-list'));
    expect(list, findsOneWidget);
    await tester.drag(list, const Offset(0, -20000));
    await tester.pumpAndSettle();

    final listBottom = tester.getRect(list).bottom;
    // The Add circle reaches this far up into the body.
    const covered = ZSpacing.addRaise + ZSpacing.addRing;
    final cards = find.descendant(of: list, matching: find.byType(Card));
    final lastCardBottom = cards.evaluate().isEmpty
        ? null
        : tester.getRect(cards.last).bottom;
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    expect(scrollable.position.extentAfter, 0, reason: 'at the end');
    if (lastCardBottom != null) {
      expect(lastCardBottom, lessThanOrEqualTo(listBottom - covered));
    }
    final padding =
        (tester.widget<ListView>(list).padding! as EdgeInsetsDirectional)
            .bottom;
    expect(padding, greaterThanOrEqualTo(covered));
  });
}
