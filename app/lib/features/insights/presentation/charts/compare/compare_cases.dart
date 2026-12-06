// T-420 (FU-544): the case strings of the select-style compare messages.
// One place, so a misspelt case can't silently fall to `other`. Each message
// branches on the exact string in [CompareCase.key].

import 'package:zaghlol_domain/zaghlol_domain.dart'
    show CompareTrend, RestTrend;

/// The cases of `insightsCompareChange` (up / down / newItem / gone / other),
/// `insightsCompareLineMain` (up / other) and `insightsCompareLineRest`
/// (up / down / other).
enum CompareCase {
  up,
  down,
  newItem,
  gone,
  other;

  /// The case string passed to the generated message.
  String get key => name;
}

/// The case of `insightsCompareSameLastYear`.
enum CompareKindCase {
  month,
  other;

  String get key => name;
}

/// How one item moved: for the tooltip's change text.
CompareCase changeCase(CompareTrend t) => switch (t) {
  CompareTrend.up => CompareCase.up,
  CompareTrend.down => CompareCase.down,
  CompareTrend.isNew => CompareCase.newItem,
  CompareTrend.gone => CompareCase.gone,
  CompareTrend.same => CompareCase.other,
};

/// The main sentence of the line: up for a rise, `other` for a fall.
CompareCase mainCase(int delta) =>
    delta > 0 ? CompareCase.up : CompareCase.other;

/// The rest sentence: up, down, or close (`other`).
CompareCase restCase(RestTrend? t) => switch (t) {
  RestTrend.up => CompareCase.up,
  RestTrend.down => CompareCase.down,
  RestTrend.close || null => CompareCase.other,
};
