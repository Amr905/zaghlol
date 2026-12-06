// T-418 (charts-plus UX C-43): Captain Zaghlol's note. A cream card with one
// short text, an optional 40 dp still avatar at the end and an optional single
// button below. Used by the category page tip and (T-420) the compare line.
// The avatar ignores pointers, so it never blocks the button or the page.

import 'package:flutter/material.dart';

import '../../features/mascot/presentation/zaghlol_avatar.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/z_tokens.dart';
import 'amount_semantics.dart';
import 'z_button.dart';

class ZaghlolNote extends StatelessWidget {
  const ZaghlolNote({
    super.key,
    required this.text,
    this.showAvatar = false,
    this.moment = ZaghlolMoment.professor,
    this.buttonLabel,
    this.onButton,
  });

  /// The already localised sentence (amounts masked when hidden).
  final String text;

  /// A 40 dp still Zaghlol at the end edge. One mascot per screen: callers
  /// that already show another leave this off.
  final bool showAvatar;
  final ZaghlolMoment moment;

  /// One optional [ZButton] (primary, 48 dp, full width) under the text.
  final String? buttonLabel;
  final VoidCallback? onButton;

  static const double avatarSize = 40;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final l = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.zaghlolBg,
        borderRadius: BorderRadius.circular(ZRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(ZSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Semantics(
                    container: true,
                    label: a11yAmounts(l, text),
                    excludeSemantics: true,
                    child: Text(
                      text,
                      key: const Key('zaghlol-note-text'),
                      style: ZType.body.copyWith(color: c.zaghlolText),
                    ),
                  ),
                ),
                if (showAvatar) ...[
                  const SizedBox(width: ZSpacing.md),
                  ZaghlolAvatar(moment: moment, size: avatarSize),
                ],
              ],
            ),
            if (buttonLabel != null) ...[
              const SizedBox(height: ZSpacing.md),
              ZButton(
                key: const Key('zaghlol-note-button'),
                label: buttonLabel!,
                onPressed: onButton,
                expand: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
