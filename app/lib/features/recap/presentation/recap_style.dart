// T-395 (C-40): the story colours. Light: the deep-green hero ground with
// white text (7.8:1) and the apricot figure (5.3:1, large text only). True
// Black: the `surface` ground, white text and the apricot figure; no deep
// green fill. All from the theme tokens.

import 'package:flutter/material.dart';

import '../../../core/theme/z_tokens.dart';

final class RecapStyle {
  const RecapStyle({
    required this.ground,
    required this.text,
    required this.figure,
    required this.track,
  });

  final Color ground;
  final Color text;
  final Color figure;

  /// Progress segments not reached yet.
  final Color track;

  static RecapStyle of(BuildContext context) {
    final c = ZColors.of(context);
    final dark = c.brightness == Brightness.dark;
    return RecapStyle(
      ground: dark ? c.surface : c.heroNumber,
      text: dark ? c.text : c.onPrimary,
      figure: dark ? c.accent : c.accentLight,
      track: (dark ? c.text : c.onPrimary).withValues(alpha: 0.3),
    );
  }
}
