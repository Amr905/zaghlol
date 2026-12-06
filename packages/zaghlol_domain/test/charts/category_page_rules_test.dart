import 'package:test/test.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

CategoryTip? tip({
  bool uncategorised = false,
  bool essential = false,
  bool currentPeriod = true,
  int slice = 207000,
  ({String key, int sum, int count})? top,
  int? previous,
}) => categoryTip(
  uncategorised: uncategorised,
  essential: essential,
  currentPeriod: currentPeriod,
  sliceMinor: slice,
  topPlace: top,
  previousMinor: previous,
);

void main() {
  const talabat = (key: 'talabat', sum: 76000, count: 16);

  test('rule 1: Talabat 36.71 % is bigPlace with saving 380.00', () {
    final t = tip(top: talabat)!;
    expect(t.kind, CategoryTipKind.bigPlace);
    expect(t.shareBp, 3671);
    expect(t.saving, 38000);
    expect(t.placeKey, 'talabat');
  });

  test('rule 1 on an essential category has no saving', () {
    final t = tip(top: talabat, essential: true)!;
    expect(t.kind, CategoryTipKind.bigPlace);
    expect(t.saving, isNull);
  });

  test('rule 1 with fewer than 8 transactions has no saving', () {
    final t = tip(top: (key: 'a', sum: 76000, count: 7))!;
    expect(t.kind, CategoryTipKind.bigPlace);
    expect(t.saving, isNull);
  });

  test('rule 1 boundary: exactly 33 % applies, 32.99 % does not', () {
    expect(
      tip(slice: 10000, top: (key: 'a', sum: 3300, count: 1))!.kind,
      CategoryTipKind.bigPlace,
    );
    final t = tip(
      slice: 100000,
      top: (key: 'a', sum: 32999, count: 1),
      currentPeriod: false,
    );
    expect(t, isNull);
  });

  test('rule 2: placeCount with saving for a non-essential small share', () {
    final t = tip(top: (key: 'a', sum: 40000, count: 9), slice: 207000)!;
    expect(t.kind, CategoryTipKind.placeCount);
    // 400.00 * 8 / 9 = 355.555... -> 355.56
    expect(t.saving, 35556);
  });

  test('rule 2 is skipped for an essential category', () {
    final t = tip(
      top: (key: 'a', sum: 40000, count: 9),
      essential: true,
      currentPeriod: false,
    );
    expect(t, isNull);
  });

  test('saving rounds half away from zero', () {
    // 5 * 8 / 16 = 2.5 -> 3
    final t = tip(top: (key: 'a', sum: 5, count: 16), slice: 100)!;
    expect(t.kind, CategoryTipKind.placeCount);
    expect(t.saving, 3);
  });

  test('rule 3: change of 10 % or more against the previous period', () {
    final t = tip(slice: 11000, previous: 10000, essential: true)!;
    expect(t.kind, CategoryTipKind.change);
    expect(t.changeBp, 1000);
    final down = tip(slice: 8000, previous: 10000)!;
    expect(down.changeBp, -2000);
    expect(tip(slice: 10999, previous: 10000, essential: true), isNull);
  });

  test('rule 3 needs a previous amount above zero', () {
    expect(tip(previous: 0, essential: true), isNull);
    expect(tip(previous: null, essential: true), isNull);
  });

  test('rule 4: cut tip only for non-essential current period', () {
    expect(tip()!.kind, CategoryTipKind.cut);
    expect(tip(essential: true), isNull);
    expect(tip(currentPeriod: false), isNull);
  });

  test('uncategorised has its own line, before everything else', () {
    final t = tip(uncategorised: true, top: talabat, previous: 1)!;
    expect(t.kind, CategoryTipKind.uncategorised);
    expect(t.saving, isNull);
  });

  test('missing inputs: no place, zero slice, empty key', () {
    expect(tip(essential: true, currentPeriod: false), isNull);
    expect(
      tip(
        slice: 0,
        top: (key: 'a', sum: 100, count: 20),
        essential: true,
        currentPeriod: false,
      ),
      isNull,
    );
    expect(
      tip(
        top: (key: '', sum: 100000, count: 20),
        essential: true,
        currentPeriod: false,
      ),
      isNull,
    );
  });
}
