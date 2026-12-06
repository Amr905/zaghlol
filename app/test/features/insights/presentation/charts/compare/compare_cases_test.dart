// T-420 (FU-544): the compare messages get their select case from one enum,
// never a typed string. Each case must reach its own branch, not `other`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';
import 'package:zaghlol/features/insights/presentation/charts/compare/compare_cases.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

void main() {
  test('the keys are the exact strings the messages branch on', () {
    expect(CompareCase.values.map((c) => c.key), [
      'up',
      'down',
      'newItem',
      'gone',
      'other',
    ]);
    expect(CompareKindCase.values.map((c) => c.key), ['month', 'other']);
  });

  test('trends map to their case', () {
    expect(changeCase(CompareTrend.up), CompareCase.up);
    expect(changeCase(CompareTrend.down), CompareCase.down);
    expect(changeCase(CompareTrend.isNew), CompareCase.newItem);
    expect(changeCase(CompareTrend.gone), CompareCase.gone);
    expect(changeCase(CompareTrend.same), CompareCase.other);
    expect(mainCase(10), CompareCase.up);
    expect(mainCase(-10), CompareCase.other);
    expect(restCase(RestTrend.up), CompareCase.up);
    expect(restCase(RestTrend.down), CompareCase.down);
    expect(restCase(RestTrend.close), CompareCase.other);
    expect(restCase(null), CompareCase.other);
  });

  for (final locale in const [Locale('en'), Locale('ar', 'EG')]) {
    test('every case reaches its own branch (${locale.languageCode})', () {
      final l = lookupAppLocalizations(locale);
      final change = {
        for (final c in CompareCase.values)
          c: l.insightsCompareChange(c.key, 'P', 'N'),
      };
      // Five cases, five different texts (a typo would repeat `other`).
      expect(change.values.toSet().length, 5);
      expect(change[CompareCase.up], contains('P'));
      expect(change[CompareCase.down], contains('P'));
      expect(change[CompareCase.newItem], isNot(contains('P')));
      expect(change[CompareCase.gone], allOf(contains('P'), contains('N')));
      expect(change[CompareCase.other], isNot(contains('P')));

      final main = {
        for (final c in [CompareCase.up, CompareCase.other])
          c: l.insightsCompareLineMain(c.key, 'I', 'D', 'C'),
      };
      expect(main.values.toSet().length, 2);

      final rest = {
        for (final c in [CompareCase.up, CompareCase.down, CompareCase.other])
          c: l.insightsCompareLineRest(c.key, 'C'),
      };
      expect(rest.values.toSet().length, 3);
      expect(rest[CompareCase.up], isNot(contains('C')));
      expect(rest[CompareCase.down], contains('C'));
      expect(rest[CompareCase.other], contains('C'));

      expect(
        l.insightsCompareSameLastYear(CompareKindCase.month.key),
        isNot(l.insightsCompareSameLastYear(CompareKindCase.other.key)),
      );
    });
  }
}
