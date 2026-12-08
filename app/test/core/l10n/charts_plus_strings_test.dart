import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/generated/app_localizations.dart';

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));
  const nums = {1: '١', 2: '٢', 3: '٣', 11: '١١'};

  group('select keys', () {
    test('insightsCompareChange', () {
      String c(AppLocalizations l, String t) =>
          l.insightsCompareChange(t, 'P', 'N');
      expect(c(ar, 'up'), 'زادت P');
      expect(c(ar, 'down'), 'قلّت P');
      expect(c(ar, 'newItem'), 'جديدة');
      expect(c(ar, 'gone'), 'قلّت P، مفيش في N');
      expect(c(ar, 'same'), 'زي ما هي');
      expect(c(en, 'up'), 'up P');
      expect(c(en, 'down'), 'down P');
      expect(c(en, 'newItem'), 'new');
      expect(c(en, 'gone'), 'down P, none in N');
      expect(c(en, 'same'), 'no change');
    });

    test('insightsCompareLineMain', () {
      expect(
        ar.insightsCompareLineMain('up', 'I', 'D', 'C'),
        'أكبر فرق كان في I: زاد D عن C.',
      );
      expect(
        ar.insightsCompareLineMain('down', 'I', 'D', 'C'),
        'أكبر فرق كان في I: قلّ D عن C.',
      );
      expect(
        en.insightsCompareLineMain('up', 'I', 'D', 'C'),
        'The biggest change was I: up D on C.',
      );
      expect(
        en.insightsCompareLineMain('down', 'I', 'D', 'C'),
        'The biggest change was I: down D on C.',
      );
    });

    test('chatAnswerMonthEnd', () {
      expect(
        ar.chatAnswerMonthEnd('left', 'T', 'A'),
        'آخر الشهر (T) هيفضل معاك ≈ A.',
      );
      expect(
        ar.chatAnswerMonthEnd('short', 'T', 'A'),
        'آخر الشهر (T) ممكن تبقى ناقص ≈ A.',
      );
      expect(
        en.chatAnswerMonthEnd('left', 'T', 'A'),
        'At month end (T) you\'ll have ≈ A left.',
      );
      expect(
        en.chatAnswerMonthEnd('short', 'T', 'A'),
        'At month end (T) you may be short by ≈ A.',
      );
    });
  });

  group('plural keys, ar', () {
    test('insightsThinNeedPlaces', () {
      String f(int c) => ar.insightsThinNeedPlaces(c, nums[c]!);
      expect(f(1), contains('من مكان كمان'));
      expect(f(2), contains('من مكانين كمان'));
      expect(f(3), contains('من ٣ أماكن كمان'));
      expect(f(11), contains('من ١١ مكان كمان'));
    });

    test('insightsThinProgress*', () {
      // Table gives few / other; two is added (حركتين); 1 falls to other.
      const have = '٦';
      final exp = <int, List<String>>{
        1: ['١ حركة', '١ شهر', '١ مكان'],
        2: ['حركتين', 'شهرين', 'مكانين'],
        3: ['٣ حركات', '٣ شهور', '٣ أماكن'],
        11: ['١١ حركة', '١١ شهر', '١١ مكان'],
      };
      for (final c in exp.keys) {
        final need = nums[c]!;
        final e = exp[c]!;
        expect(ar.insightsThinProgressTxns(c, have, need), '$have من ${e[0]}');
        expect(
          ar.insightsThinProgressMonths(c, have, need),
          '$have من ${e[1]}',
        );
        expect(
          ar.insightsThinProgressPlaces(c, have, need),
          '$have من ${e[2]}',
        );
      }
    });

    test('insightsChartsTxnsCount / PlacesCount', () {
      expect(ar.insightsChartsTxnsCount(1, '١'), 'حركة');
      expect(ar.insightsChartsTxnsCount(2, '٢'), 'حركتين');
      expect(ar.insightsChartsTxnsCount(3, '٣'), '٣ حركات');
      expect(ar.insightsChartsTxnsCount(11, '١١'), '١١ حركة');
      expect(ar.insightsChartsPlacesCount(1, '١'), 'مكان');
      expect(ar.insightsChartsPlacesCount(2, '٢'), 'مكانين');
      expect(ar.insightsChartsPlacesCount(3, '٣'), '٣ أماكن');
      expect(ar.insightsChartsPlacesCount(11, '١١'), '١١ مكان');
    });

    test('insightsCatPageAllTxns', () {
      expect(ar.insightsCatPageAllTxns('C', 1, '١'), 'شوف حركة C');
      for (final c in [2, 3, 11]) {
        expect(
          ar.insightsCatPageAllTxns('C', c, nums[c]!),
          'شوف كل حركات C (${nums[c]})',
        );
      }
    });
  });

  group('plural keys, en', () {
    test('counts 1, 2, 3, 11', () {
      expect(en.insightsThinNeedPlaces(1, '1'), contains('1 more place for'));
      for (final c in [2, 3, 11]) {
        expect(en.insightsThinNeedPlaces(c, '$c'), contains('$c more places'));
        expect(
          en.insightsThinProgressTxns(c, '6', '$c'),
          '6 of $c transactions',
        );
        expect(en.insightsThinProgressMonths(c, '6', '$c'), '6 of $c months');
        expect(en.insightsThinProgressPlaces(c, '6', '$c'), '6 of $c places');
        expect(en.insightsChartsTxnsCount(c, '$c'), '$c transactions');
        expect(en.insightsChartsPlacesCount(c, '$c'), '$c places');
        expect(
          en.insightsCatPageAllTxns('C', c, '$c'),
          'See all C transactions ($c)',
        );
      }
      expect(en.insightsThinProgressTxns(1, '1', '1'), '1 of 1 transaction');
      expect(en.insightsThinProgressMonths(1, '1', '1'), '1 of 1 month');
      expect(en.insightsThinProgressPlaces(1, '1', '1'), '1 of 1 place');
      expect(en.insightsChartsTxnsCount(1, '1'), '1 transaction');
      expect(en.insightsChartsPlacesCount(1, '1'), '1 place');
      expect(en.insightsCatPageAllTxns('C', 1, '1'), 'See the C transaction');
    });
  });

  test('displayed numbers are passed through and no cycle word', () {
    expect(ar.insightsCompareAverage('٣ شهور'), 'متوسط ٣ شهور');
    expect(
      ar.insightsCatPageTipPlaceCount('P', '٣ مرات', 'T'),
      'دفعت لـP ٣ مرات في T.',
    );
    expect(en.insightsCompareAverage('3 months'), 'Average of 3 months');
    final all = <String>[
      ar.insightsCompareWith,
      ar.insightsCompareChange('same', 'P', 'N'),
      ar.insightsCompareLineRest('other', 'C'),
      ar.insightsCompareLineFlat('N', 'C'),
      ar.insightsCatPageSubtitle('P', 'S'),
      ar.insightsThinLeft('W'),
      ar.chatAnswerPace('up', 'D', 'S', 'P', 'I'),
      ar.chatAnswerPaceNoBudget('other', 'S', 'D', 'R'),
      ar.chatAnswerPaceDrivers('L'),
      ar.chatAnswerPaceNoDrivers,
      ar.chatAnswerTopSpendDay('S', 'D', 'A', 'C'),
      ar.chatChartChipCompare('P'),
      ar.insightsCompareOpenNote('N'),
      ar.insightsCatPageBudgetNote('N'),
    ];
    for (final s in all) {
      expect(s, isNot(contains('دورة')));
    }
    expect(
      ar.chatAnswerTopSpendDay('S', 'D', 'A', 'C'),
      contains('وأكبر جزء منه على C'),
    );
  });
}
