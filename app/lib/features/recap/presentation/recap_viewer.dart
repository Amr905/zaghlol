// T-395 (S-28, C-40): the monthly recap as a story. Tap the end side for the
// next card and the start side for the previous one (the zones follow the
// reading direction, so they swap in RTL); swipe down or the close button
// leaves. Nothing advances by itself and nothing times out. Light: deep-green
// ground with white text and an apricot figure; True Black: the `surface`
// ground. A hard month gets the neutral copy set and never the proud pose
// (FR-RCP-05). Nothing is sent anywhere; sharing goes through the OS sheet.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/locale_providers.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_button.dart';
import '../../../core/ui/z_chip.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../application/recap_view_providers.dart';
import 'recap_card_text.dart';
import 'recap_share_sheet.dart';
import 'recap_style.dart';

/// Share of the width each tap zone covers (C-40: at least 40 %).
const double recapTapZoneFraction = 0.4;

/// Loads the period and shows it; owns the loading, error and empty states.
class RecapViewerScreen extends ConsumerWidget {
  const RecapViewerScreen({super.key, required this.periodStart});

  final String periodStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = RecapStyle.of(context);
    final periods = ref.watch(recapPeriodsProvider);
    return Scaffold(
      backgroundColor: s.ground,
      body: SafeArea(
        child: periods.when(
          // Marking a recap seen reloads the list; the story must not restart.
          skipLoadingOnReload: true,
          loading: () => Stack(
            children: [
              Center(
                child: Semantics(
                  label: l.shareStudioRendering,
                  child: CircularProgressIndicator(color: s.figure),
                ),
              ),
              const Align(
                alignment: AlignmentDirectional.topEnd,
                child: RecapCloseButton(),
              ),
            ],
          ),
          error: (_, _) => _Message(
            text: l.commonErrorLoadFailed,
            action: l.commonActionTryAgain,
            onAction: () => ref.invalidate(recapPeriodsProvider),
          ),
          data: (list) {
            final matches = list.where((p) => p.periodStart == periodStart);
            if (matches.isEmpty) return _Message(text: l.insightsRecapsEmpty);
            return RecapViewer(period: matches.first);
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final s = RecapStyle.of(context);
    return Stack(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  textAlign: TextAlign.center,
                  style: ZType.title.copyWith(color: s.text),
                ),
                if (action != null) ...[
                  const SizedBox(height: ZSpacing.lg),
                  ZButton(label: action!, onPressed: onAction),
                ],
              ],
            ),
          ),
        ),
        const Align(
          alignment: AlignmentDirectional.topEnd,
          child: RecapCloseButton(),
        ),
      ],
    );
  }
}

class RecapCloseButton extends StatelessWidget {
  const RecapCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    final s = RecapStyle.of(context);
    return IconButton(
      key: const ValueKey('recap-close'),
      tooltip: AppLocalizations.of(context).insightsRecapCloseA11y,
      constraints: const BoxConstraints(
        minWidth: ZSpacing.minTarget,
        minHeight: ZSpacing.minTarget,
      ),
      icon: Icon(Icons.close, color: s.text),
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/// The story of one period.
class RecapViewer extends ConsumerStatefulWidget {
  const RecapViewer({super.key, required this.period});

  final RecapPeriod period;

  @override
  ConsumerState<RecapViewer> createState() => _RecapViewerState();
}

class _RecapViewerState extends ConsumerState<RecapViewer> {
  int _currency = 0; // the primary currency is first (FR-RCP-06)
  int _card = 0;
  final _marked = <String>{};

  RecapEntry get _entry => widget.period.entries[_currency];

  @override
  void initState() {
    super.initState();
    _markSeen();
  }

  void _markSeen() {
    final e = _entry;
    if (!_marked.add(e.currency.code)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) markRecapSeen(ref, e);
    });
  }

  void _go(int delta, int count) {
    final next = (_card + delta).clamp(0, count - 1);
    if (next != _card) setState(() => _card = next);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = RecapStyle.of(context);
    final entry = _entry;
    final slots = recapSlotsOf(entry);
    final index = _card.clamp(0, slots.length - 1);
    final slot = slots[index];
    final last = index == slots.length - 1;
    final tone = recapToneOf(entry);
    final lang = Localizations.localeOf(context).languageCode;
    final month = recapMonthName(entry.periodStart, lang);
    final text = recapCardText(ref, context, entry, slot);
    final digits = ref.watch(digitsModeProvider(lang));
    final position = l.insightsRecapProgress(
      digits.render('${index + 1}'),
      digits.render('${slots.length}'),
    );
    final reduce =
        MediaQuery.disableAnimationsOf(context) ||
        ref.watch(reduceMotionProvider);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ZSpacing.lg,
              ZSpacing.sm,
              ZSpacing.lg,
              0,
            ),
            child: _Progress(count: slots.length, current: index),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: ZSpacing.lg),
                  child: Semantics(
                    header: true,
                    // Two runs, no "·": beside an Arabic digit the dot reads
                    // as part of the number (T-435).
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l.insightsRecapTitle(month),
                            style: ZType.label.copyWith(color: s.text),
                          ),
                        ),
                        const SizedBox(width: ZSpacing.sm),
                        Text(
                          position,
                          style: ZType.label.copyWith(color: s.text),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const RecapCloseButton(),
            ],
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: '$position. ${text.spoken}',
                    excludeSemantics: true,
                    child: AnimatedSwitcher(
                      duration: reduce ? Duration.zero : ZMotion.standard,
                      child: KeyedSubtree(
                        key: ValueKey('${entry.currency.code}-$index'),
                        child: _CardBody(
                          text: text,
                          tone: tone,
                          kind: slot.card?.kind,
                          last: last,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: _Zone(
                          key: const ValueKey('recap-zone-prev'),
                          label: l.insightsRecapPrevA11y,
                          onTap: () => _go(-1, slots.length),
                        ),
                      ),
                      const Spacer(flex: 2),
                      Expanded(
                        flex: 4,
                        child: _Zone(
                          key: const ValueKey('recap-zone-next'),
                          label: l.insightsRecapNextA11y,
                          onTap: () => _go(1, slots.length),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ZSpacing.lg,
              ZSpacing.sm,
              ZSpacing.lg,
              ZSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.period.entries.length > 1)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: ZSpacing.sm,
                    ),
                    child: Wrap(
                      spacing: ZSpacing.sm,
                      runSpacing: ZSpacing.sm,
                      children: [
                        for (var i = 0; i < widget.period.entries.length; i++)
                          ZChip(
                            label: widget.period.entries[i].currency.code,
                            selected: i == _currency,
                            onTap: () => setState(() {
                              _currency = i;
                              _card = 0;
                              _markSeen();
                            }),
                          ),
                      ],
                    ),
                  ),
                ZButton(
                  key: const ValueKey('recap-share'),
                  label: l.insightsRecapShare,
                  variant: ZButtonVariant.gold,
                  expand: true,
                  onPressed: () =>
                      showRecapShareSheet(context, entry: entry, slot: slot),
                ),
                const SizedBox(height: ZSpacing.xs),
                Text(
                  l.insightsRecapShareNote,
                  textAlign: TextAlign.center,
                  style: ZType.caption.copyWith(color: s.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Zone extends StatelessWidget {
  const _Zone({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox.expand(),
    ),
  );
}

/// C-40 progress: one segment per card, the first at the start edge.
class _Progress extends StatelessWidget {
  const _Progress({required this.count, required this.current});
  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final s = RecapStyle.of(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsetsDirectional.only(
                  end: i == count - 1 ? 0 : ZSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: i <= current ? s.figure : s.track,
                  borderRadius: BorderRadius.circular(ZRadius.pill),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardBody extends ConsumerWidget {
  const _CardBody({
    required this.text,
    required this.tone,
    required this.kind,
    required this.last,
  });

  final RecapCardText text;
  final RecapTone tone;
  final RecapCardKind? kind;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = RecapStyle.of(context);
    final c = ZColors.of(context);
    final good = tone == RecapTone.good;
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ZSpacing.xl,
        vertical: ZSpacing.lg,
      ),
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Spacer(),
                // Hard month: never the proud pose (FR-RCP-05).
                ZaghlolAvatar(
                  moment: good ? ZaghlolMoment.proud : ZaghlolMoment.tourGuide,
                  size: 72,
                ),
              ],
            ),
            if (text.headline != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    text.headline!,
                    style: ZType.display.copyWith(
                      color: s.figure,
                      fontSize: 56,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            if (text.label != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.sm),
                child: Text(
                  text.label!,
                  style: ZType.title.copyWith(color: s.text),
                ),
              ),
            if (text.line != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: ZSpacing.md),
                child: Text(
                  text.line!,
                  style: ZType.body.copyWith(color: s.text),
                ),
              ),
            if (last) ...[
              const SizedBox(height: ZSpacing.xl),
              Container(
                padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
                decoration: BoxDecoration(
                  color: c.zaghlolBg,
                  borderRadius: BorderRadius.circular(ZRadius.card),
                ),
                child: Text(
                  good ? l.mascotRecapGood : l.mascotRecapHard,
                  style: ZType.body.copyWith(color: c.zaghlolText),
                ),
              ),
              const SizedBox(height: ZSpacing.md),
              Text(
                l.insightsRecapSeeYou,
                style: ZType.body.copyWith(color: s.text),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
