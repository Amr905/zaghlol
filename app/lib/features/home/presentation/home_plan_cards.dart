// T-393 (D-105, FR-HOME-07/08, C-39): the next-due strip and the streak card
// on Home. Both are status, not prompts. They read their own providers, so a
// slow or failed read only leaves them out; Home never waits for them.
// A missed day is drawn neutral (no warning colour, BR-STK-02).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/date_format.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/amount_semantics.dart';
import '../../../core/ui/z_card.dart';
import '../../../core/ui/z_sheet.dart';
import '../../budget/application/budget_providers.dart' show todayProvider;
import '../../forecast/presentation/forecast_screen.dart';
import '../../insights/domain/overview_models.dart';
import '../../insights/presentation/v2/v2_format.dart' show isolate;
import '../../settings/presentation/preferences_screen.dart';
import '../application/home_plan_providers.dart';
import 'home_format.dart';

/// FR-HOME-08: "Next: a bill in 3 days  -1,250 EGP"; tap opens S-26.
class HomeNextDueStrip extends ConsumerWidget {
  const HomeNextDueStrip({super.key, required this.format, this.onOpen});

  final HomeFormat format;

  /// Test hook; defaults to [openForecast].
  final void Function(BuildContext context, UpcomingDue due)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(homeNextDueProvider).value;
    if (due == null) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
    return NextDueStripView(
      due: due,
      days: due.date.difference(today),
      format: format,
      onTap: () => onOpen != null
          ? onOpen!(context, due)
          : openForecast(context, code: due.amount.currency.code),
    );
  }
}

/// The strip itself, for goldens.
class NextDueStripView extends StatelessWidget {
  const NextDueStripView({
    super.key,
    required this.due,
    required this.days,
    required this.format,
    required this.onTap,
  });

  final UpcomingDue due;
  final int days;
  final HomeFormat format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final n = days < 0 ? 0 : days;
    final label = due.overdue
        ? l.homeNextDueOverdue(
            due.name,
            ZDateFormat.dayMonth(
              DateTime(due.date.year, due.date.month, due.date.day),
              format.languageCode,
              format.digits,
            ),
          )
        : l.homeNextDueLabel(n, due.name, format.count(n));
    final amount = isolate(format.money(due.amount));
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
      child: Semantics(
        button: true,
        label: a11yAmounts(l, '$label, $amount'),
        excludeSemantics: true,
        child: ZCard(
          key: const ValueKey('home-next-due'),
          onTap: onTap,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: ZSpacing.lg,
            vertical: ZSpacing.xs,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: ZSpacing.minTarget),
            child: Row(
              children: [
                Icon(Icons.event_outlined, color: c.primary),
                const SizedBox(width: ZSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: ZType.bodySmall.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: ZSpacing.sm),
                Text(
                  amount,
                  style: ZType.bodySmall.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.chevron_right, color: c.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// C-39: the run, the best, and the 7 dots of the week.
class HomeStreakCard extends ConsumerWidget {
  const HomeStreakCard({super.key, required this.format});

  final HomeFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(homeStreakProvider).value;
    if (streak == null) return const SizedBox.shrink();
    return StreakCardView(
      streak: streak,
      format: format,
      onTap: () => showStreakInfo(context),
    );
  }
}

class StreakCardView extends StatelessWidget {
  const StreakCardView({
    super.key,
    required this.streak,
    required this.format,
    required this.onTap,
  });

  final HomeStreak streak;
  final HomeFormat format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final lang = format.languageCode;
    final title = streak.run == 0
        ? l.homeStreakZero
        : l.homeStreakTitle(streak.run, format.count(streak.run));
    final showBest = streak.best > 0 && streak.best >= streak.run;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
      child: Semantics(
        button: true,
        container: true,
        hint: l.homeStreakTapHint,
        child: ZCard(
          key: const ValueKey('home-streak'),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.local_fire_department, color: c.accent),
                  const SizedBox(width: ZSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: ZType.bodySmall.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (showBest)
                          Text(
                            l.homeStreakBest(format.count(streak.best)),
                            style: ZType.caption.copyWith(color: c.textMuted),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ZSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 7; i++)
                    _Dot(
                      state: streak.dots[i],
                      letter: DateFormat('EEEEE', lang).format(_day(i)),
                      weekday: DateFormat('EEEE', lang).format(_day(i)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _day(int i) {
    final d = streak.weekStart.plusDays(i);
    return DateTime(d.year, d.month, d.day);
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.state,
    required this.letter,
    required this.weekday,
  });

  final StreakDot state;
  final String letter;
  final String weekday;

  static const double _size = 28;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = ZColors.of(context);
    final String? label = switch (state) {
      StreakDot.kept => l.homeStreakDayKeptA11y(weekday),
      StreakDot.missed => l.homeStreakDayMissedA11y(weekday),
      StreakDot.today => l.homeStreakDayOpenA11y(weekday),
      _ => null,
    };
    final Widget circle = switch (state) {
      StreakDot.kept => DecoratedBox(
        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
        child: Icon(Icons.check, size: 16, color: c.onPrimary),
      ),
      // Neutral: a quiet filled circle, never a warning colour.
      StreakDot.missed => DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceAlt,
          shape: BoxShape.circle,
          border: Border.all(color: c.textMuted),
        ),
      ),
      StreakDot.today => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.primary, width: 2),
        ),
      ),
      _ => DecoratedBox(
        decoration: BoxDecoration(color: c.surfaceAlt, shape: BoxShape.circle),
      ),
    };
    final dot = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: _size, height: _size, child: circle),
        const SizedBox(height: ZSpacing.xs),
        Text(letter, style: ZType.caption.copyWith(color: c.textMuted)),
      ],
    );
    return label == null
        ? ExcludeSemantics(child: dot)
        : Semantics(label: label, excludeSemantics: true, child: dot);
  }
}

/// The rule in one sentence and a way to Preferences (BR-STK-01).
Future<void> showStreakInfo(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showZSheet<void>(
    context: context,
    title: l.settingsPrefsShowStreak,
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.homeStreakExplain,
          style: ZType.body.copyWith(color: ZColors.of(ctx).text),
        ),
        const SizedBox(height: ZSpacing.md),
        TextButton(
          key: const ValueKey('streak-open-prefs'),
          style: TextButton.styleFrom(
            minimumSize: const Size(ZSpacing.minTarget, ZSpacing.minTarget),
          ),
          onPressed: () {
            final nav = Navigator.of(ctx);
            nav.pop();
            nav.push<void>(
              MaterialPageRoute(builder: (_) => const PreferencesScreen()),
            );
          },
          child: Text(AppLocalizations.of(ctx).settingsPrefsTitle),
        ),
      ],
    ),
  );
}
