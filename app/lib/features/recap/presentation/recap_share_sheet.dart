// T-395 (FR-RCP-03, FR-SHR-01..03): shares one recap card as an image through
// the OS share sheet (the `share_cards` staging seam; nothing is uploaded).
// The image shows percentages and words only: no amount, no account name or
// number, whatever the viewer shows. The saved-share card uses the existing
// "savings" share template.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zaghlol_domain/zaghlol_domain.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/z_tokens.dart';
import '../../../core/ui/z_banner.dart';
import '../../../core/ui/z_button.dart';
import '../../../core/ui/z_sheet.dart';
import '../../mascot/presentation/zaghlol_avatar.dart';
import '../../share_cards/application/share_providers.dart';
import '../../share_cards/domain/share_figures.dart';
import '../../share_cards/presentation/share_card.dart';
import '../application/recap_view_providers.dart';
import 'recap_card_text.dart';

Future<void> showRecapShareSheet(
  BuildContext context, {
  required RecapEntry entry,
  required RecapSlot slot,
}) {
  final l = AppLocalizations.of(context);
  return showZSheet<void>(
    context: context,
    title: l.shareStudioTitle,
    builder: (_) => RecapShareBody(entry: entry, slot: slot),
  );
}

class RecapShareBody extends ConsumerStatefulWidget {
  const RecapShareBody({super.key, required this.entry, required this.slot});

  final RecapEntry entry;
  final RecapSlot slot;

  @override
  ConsumerState<RecapShareBody> createState() => _RecapShareBodyState();
}

class _RecapShareBodyState extends ConsumerState<RecapShareBody> {
  final _boundary = GlobalKey();
  bool _busy = false;
  bool _failed = false;

  Future<void> _share() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final b =
          _boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('render');
      await ref.read(shareSheetProvider).sharePng(data.buffer.asUint8List());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final f = widget.entry.payload.figures;
    final card = widget.slot.card;
    final savedBp = f.savedBps ?? 0;
    final useTemplate =
        card != null &&
        card.kind == RecapCardKind.saved &&
        card.copyKey != RecapCopyKey.savedHard &&
        savedBp > 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          key: _boundary,
          child: useTemplate
              ? ShareCard(
                  figure: ShareFigure(
                    template: ShareTemplate.savings,
                    percentBp: savedBp,
                    amount: f.income - f.netSpend,
                  ),
                  showAmounts: false,
                )
              : RecapShareImage(entry: widget.entry, slot: widget.slot),
        ),
        const SizedBox(height: ZSpacing.sm),
        Text(
          l.insightsRecapShareNoAmount,
          textAlign: TextAlign.center,
          style: ZType.caption.copyWith(color: ZColors.of(context).textMuted),
        ),
        if (_failed) ...[
          const SizedBox(height: ZSpacing.sm),
          ZBanner(message: l.shareStudioRenderFailed, tone: ZBannerTone.error),
        ],
        const SizedBox(height: ZSpacing.lg),
        ZButton(
          label: l.shareStudioShare,
          expand: true,
          loading: _busy,
          onPressed: _share,
        ),
        const SizedBox(height: ZSpacing.lg),
      ],
    );
  }
}

/// The share image of a card other than the savings template. Brand card
/// style of C-34; words and percentages only.
class RecapShareImage extends ConsumerWidget {
  const RecapShareImage({super.key, required this.entry, required this.slot});

  final RecapEntry entry;
  final RecapSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ZColors.of(context);
    final l = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = recapCardText(ref, context, entry, slot, forShare: true);
    final month = recapMonthName(entry.periodStart, lang);
    final good = recapToneOf(entry) == RecapTone.good;
    return Semantics(
      container: true,
      label: l.shareStudioPreviewA11y(
        [l.insightsRecapTitle(month), text.spoken].join('. '),
      ),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsetsDirectional.all(ZSpacing.xl),
        decoration: BoxDecoration(
          color: c.accentLight,
          borderRadius: BorderRadius.circular(ZRadius.card),
          border: Border.all(color: c.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ZaghlolAvatar(
                  moment: good ? ZaghlolMoment.proud : ZaghlolMoment.tourGuide,
                  size: 72,
                ),
                const SizedBox(width: ZSpacing.md),
                Expanded(
                  child: Text(
                    l.insightsRecapTitle(month),
                    style: ZType.titleSmall.copyWith(color: c.onAccent),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ZSpacing.lg),
            if (text.headline != null)
              Text(
                text.headline!,
                style: ZType.headline.copyWith(color: c.onAccent),
              ),
            if (text.label != null)
              Text(text.label!, style: ZType.title.copyWith(color: c.onAccent)),
            if (text.headline == null && text.label == null)
              Text(
                good ? l.mascotRecapGood : l.mascotRecapHard,
                style: ZType.title.copyWith(color: c.onAccent),
              ),
            const SizedBox(height: ZSpacing.lg),
            Text(
              l.shareStudioHashtag,
              style: ZType.body.copyWith(color: c.onAccent),
            ),
          ],
        ),
      ),
    );
  }
}
