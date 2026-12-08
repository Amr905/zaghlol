// T-387: the read model the goals screens draw (S-47, S-48, S-40 block, S-12).
// Pure: built from a goal row, its entries, the payday schedule and today.
// Money stays integer minor units (milligrams for a gold goal).

import 'package:flutter/material.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/goals_dao.dart' show GoalStatus, GoalUnit;

/// The chip a goal shows (C-37). A goal with no target has none.
enum GoalStanding { none, onTrack, behind, reached, datePassed }

/// Icon names a goal may store (the column holds `[a-z0-9_]` only).
const List<String> kGoalIconNames = [
  'savings',
  'flight',
  'phone',
  'home',
  'car',
  'wedding',
  'school',
  'emergency',
  'gold',
];

IconData goalIconData(String name) => switch (name) {
  'flight' => Icons.flight_rounded,
  'phone' => Icons.smartphone_rounded,
  'home' => Icons.home_rounded,
  'car' => Icons.directions_car_rounded,
  'wedding' => Icons.favorite_rounded,
  'school' => Icons.school_rounded,
  'emergency' => Icons.health_and_safety_rounded,
  'gold' => Icons.workspace_premium_rounded,
  _ => Icons.savings_rounded,
};

final class GoalView {
  const GoalView({
    required this.row,
    required this.saved,
    required this.standing,
    required this.monthsLeft,
    required this.needed,
    required this.catchUp,
    this.counted = true,
  });

  final GoalRow row;

  /// Saved so far: minor units, or milligrams for a gold goal.
  final int saved;
  final GoalStanding standing;

  /// Pay cycles until the target date; null without a date or once past.
  final int? monthsLeft;

  /// Needed each cycle (same unit as [saved]); null when not computable.
  final int? needed;

  /// How much more per cycle than planned (or than the recent average) the
  /// goal needs to make its date; set only when behind.
  final int? catchUp;

  /// False for a goal linked to a hidden account (D-101): it saves 0 and says so.
  final bool counted;

  String get id => row.id;
  bool get isGold => row.unit == GoalUnit.gold;
  bool get isArchived => row.status == GoalStatus.archived;
  bool get isLinked => row.linkedAccountId != null;
  int? get target => row.targetMinor;
  Currency? get currency =>
      row.currency == null ? null : Currency.of(row.currency!);

  /// 0..100, rounded down.
  int get percent {
    final t = target;
    if (t == null || t <= 0) return 0;
    final p = saved * 100 ~/ t;
    return p > 100 ? 100 : p;
  }

  double get fraction => percent / 100;
  int? get toGo {
    final t = target;
    if (t == null) return null;
    return t > saved ? t - saved : 0;
  }

  CivilDate? get targetDate =>
      row.targetDate == null ? null : CivilDate.tryParse(row.targetDate!);
}

GoalView buildGoalView({
  required GoalRow row,
  required List<GoalEntry> entries,
  required PaydaySchedule schedule,
  required CivilDate today,
  int? savedOverride,
  bool counted = true,
}) {
  final saved = savedOverride ?? savedAmount(entries);
  final target = row.targetMinor;
  final date = row.targetDate == null
      ? null
      : CivilDate.tryParse(row.targetDate!);
  final reached =
      target != null &&
      (row.status == GoalStatus.reached ||
          isReached(saved: saved, target: target));
  int? months;
  int? needed;
  int? catchUp;
  var standing = GoalStanding.none;
  if (target != null && row.status != GoalStatus.archived) {
    if (reached) {
      standing = GoalStanding.reached;
    } else if (date != null && date < today) {
      standing = GoalStanding.datePassed;
    } else {
      standing = GoalStanding.onTrack;
      if (date != null) {
        months = monthsLeft(schedule: schedule, today: today, target: date);
        needed = row.unit == GoalUnit.gold
            ? neededMilligrams(
                targetMg: target,
                savedMg: saved,
                monthsLeft: months,
              )
            : target > saved
            ? ((target - saved) + months - 1) ~/ months
            : 0;
        final avg = _recentAverage(entries, schedule, today);
        if (isBehind(
          hasTargetDate: true,
          needed: needed,
          planned: row.plannedMinor,
          averageLast3: avg,
        )) {
          standing = GoalStanding.behind;
          final base = row.plannedMinor > 0 ? row.plannedMinor : avg;
          catchUp = needed - base;
        }
      }
    }
  }
  return GoalView(
    row: row,
    saved: saved,
    standing: standing,
    monthsLeft: months,
    needed: needed,
    catchUp: catchUp,
    counted: counted,
  );
}

/// The average net saved over the last three completed pay cycles.
int _recentAverage(
  List<GoalEntry> entries,
  PaydaySchedule schedule,
  CivilDate today,
) {
  final nets = <int>[];
  var cycle = schedule.cycleOn(today);
  for (var i = 0; i < 3; i++) {
    cycle = schedule.cycleOn(cycle.start.plusDays(-1));
    nets.add(netInCycle(entries, cycle));
  }
  return averageLast3(nets.reversed.toList());
}

/// The last day of the month of [month] (1-12) in [year]: the date a goal
/// "by month" is stored as.
CivilDate lastDayOfMonth(int year, int month) =>
    CivilDate(year, month, CivilDate.daysInMonth(year, month));

/// Milligrams from a typed grams text (up to three decimals); null when it is
/// not a positive number. Integer arithmetic only.
int? parseGramsToMg(String normalized) {
  final m = RegExp(r'^(\d+)(?:[.,](\d{1,3}))?$').firstMatch(normalized.trim());
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  final frac = (m.group(2) ?? '').padRight(3, '0');
  final mg = whole * 1000 + int.parse(frac);
  return mg > 0 ? mg : null;
}

/// A decimal grams text from milligrams: `5`, `0.5`, `1.25` (no trailing zeros).
String gramsText(int mg) {
  final whole = mg ~/ 1000;
  var frac = (mg % 1000).toString().padLeft(3, '0');
  frac = frac.replaceFirst(RegExp(r'0+$'), '');
  return frac.isEmpty ? '$whole' : '$whole.$frac';
}
