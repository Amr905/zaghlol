import 'dart:async';

import 'package:flutter/material.dart';

import '../../features/mascot/presentation/zaghlol_avatar.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/z_tokens.dart';
import 'amount_semantics.dart';

/// Captain Zaghlol's speech card (mockups 03 / 25): apricot cream card, the bird at
/// the start, text after it. The bird ignores pointers.
class ZMascotBubble extends StatefulWidget {
  const ZMascotBubble({
    super.key,
    required this.message,
    this.moment = ZaghlolMoment.proud,
    this.avatarSize = 64,
    this.trimHeadroom = false,
    this.onTap,
    this.replay = 0,
  });

  final String message;
  final ZaghlolMoment moment;
  final double avatarSize;

  /// T-274: see [ZaghlolAvatar.trimHeadroom].
  final bool trimHeadroom;
  final VoidCallback? onTap;

  /// T-276: bump to replay a one-off moment (T-099 tap easter egg) on the
  /// same avatar; a changing key would reload the artboard.
  final int replay;

  /// How long the beak moves after a new line appears (T-215, `talk` input).
  static const talkDuration = Duration(milliseconds: 1200);

  @override
  State<ZMascotBubble> createState() => _ZMascotBubbleState();
}

class _ZMascotBubbleState extends State<ZMascotBubble> {
  bool _talk = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTalk();
  }

  @override
  void didUpdateWidget(ZMascotBubble old) {
    super.didUpdateWidget(old);
    if (old.message != widget.message) {
      setState(() {});
      _startTalk();
    }
  }

  void _startTalk() {
    _talk = true;
    _timer?.cancel();
    _timer = Timer(ZMascotBubble.talkDuration, () {
      if (mounted) setState(() => _talk = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final moment = widget.moment;
    final avatarSize = widget.avatarSize;
    final trimHeadroom = widget.trimHeadroom;
    final onTap = widget.onTap;
    final c = ZColors.of(context);
    final radius = BorderRadius.circular(ZRadius.card);
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.zaghlolBg,
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: c.shadow,
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: ZSpacing.md,
                vertical: ZSpacing.sm,
              ),
              child: Row(
                children: [
                  ZaghlolAvatar(
                    moment: moment,
                    replay: widget.replay,
                    talk: _talk,
                    size: avatarSize,
                    trimHeadroom: trimHeadroom,
                  ),
                  const SizedBox(width: ZSpacing.md),
                  Expanded(
                    // D-67: a screen reader says "amount hidden", never `****`.
                    child: Semantics(
                      label: a11yAmounts(AppLocalizations.of(context), message),
                      excludeSemantics: true,
                      child: Text(
                        message,
                        style: ZType.bodySmall.copyWith(
                          color: c.zaghlolText,
                          fontSize: 15,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
