// T-097 (FR-ONB-10, D-21, A-65): "ask later, in context". Pure decision logic:
// which setup suggestion, if any, Home should offer now. Each is offered once
// and, once handled (shown or dismissed), never again. No UI and no strings
// here: T-104 renders [SetupSuggestion.messageKey].

import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/settings/settings_keys.dart';
import '../../../core/settings/settings_repository.dart';

enum SetupSuggestionKind {
  /// First full cycle finished and no budget set.
  budget('budget', 'suggestBudget'),

  /// A-65: 7 days after install, free backup.
  backup('backup', 'suggestBackup'),

  /// T-396 (FR-ONB-14, A-77): "Saving for something?", last in the order.
  goal('goal', 'suggestGoal');

  const SetupSuggestionKind(this.slug, this.messageKey);

  /// Stored in `setup_suggestions_handled`.
  final String slug;

  /// The l10n key T-104 renders.
  final String messageKey;
}

final class SetupSuggestion {
  const SetupSuggestion(this.kind);

  final SetupSuggestionKind kind;

  @override
  bool operator ==(Object other) =>
      other is SetupSuggestion && other.kind == kind;

  @override
  int get hashCode => kind.hashCode;
}

/// A-65: days since install before the backup suggestion.
const int backupSuggestionAfterDays = 7;

/// What the engine knows (all local civil dates).
final class SetupContext {
  const SetupContext({
    required this.today,
    required this.installedOn,
    required this.paydayConfigured,
    required this.hasBudgets,
    required this.backupExists,
    this.latestSalaryCredit,
    this.firstCycleEnd,
    this.goalsEnabled = false,
    this.hasGoals = false,
    this.transactionCount = 0,
  });

  final CivilDate today;
  final CivilDate installedOn;

  /// An explicit payday setting exists (`Settings.paydayEras` not null).
  final bool paydayConfigured;
  final bool hasBudgets;
  final bool backupExists;

  /// Date of the latest salary-like credit (income direction), if any.
  final CivilDate? latestSalaryCredit;

  /// End (inclusive) of the user's first full cycle, if one exists.
  final CivilDate? firstCycleEnd;

  /// The goals gate is on (A-71).
  final bool goalsEnabled;

  /// Any goal exists, in any status.
  final bool hasGoals;

  /// Live captured or logged transactions.
  final int transactionCount;
}

/// A-77: transactions needed before the goal question.
const int goalSuggestionAfterTransactions = 5;

/// The one suggestion to show now, or null. Order: budget, backup, goal.
/// Suggestions in [handled] (slugs) are skipped.
SetupSuggestion? nextSetupSuggestion(
  SetupContext c, {
  Set<String> handled = const {},
}) {
  bool open(SetupSuggestionKind k) => !handled.contains(k.slug);

  // T-246 (D-81): the payday is no longer suggested; it follows the salary
  // by itself (PaydayAutoService) and Home shows an Undo banner instead.
  final end = c.firstCycleEnd;
  if (open(SetupSuggestionKind.budget) &&
      !c.hasBudgets &&
      end != null &&
      c.today.epochDay > end.epochDay) {
    return const SetupSuggestion(SetupSuggestionKind.budget);
  }
  if (open(SetupSuggestionKind.backup) &&
      !c.backupExists &&
      c.today.epochDay - c.installedOn.epochDay >= backupSuggestionAfterDays) {
    return const SetupSuggestion(SetupSuggestionKind.backup);
  }
  if (open(SetupSuggestionKind.goal) &&
      c.goalsEnabled &&
      !c.hasGoals &&
      c.transactionCount >= goalSuggestionAfterTransactions) {
    return const SetupSuggestion(SetupSuggestionKind.goal);
  }
  return null;
}

/// Persists "handled" so a suggestion is never offered twice.
final class SetupSuggestionStore {
  SetupSuggestionStore(this._settings);

  final SettingsRepository _settings;

  Future<Set<String>> handled() =>
      _settings.get(Settings.setupSuggestionsHandled);

  /// Call when the card is shown or dismissed.
  Future<void> markHandled(SetupSuggestionKind kind) async {
    final now = await handled();
    await _settings.set(Settings.setupSuggestionsHandled, {...now, kind.slug});
  }

  Future<SetupSuggestion?> next(SetupContext c) async =>
      nextSetupSuggestion(c, handled: await handled());
}
