// T-420 (UX §1.4): the tooltip band above the columns. It holds the hint or
// the inverted pill (the pace chart's tip look), so the pill never covers a
// bar and the page never jumps. The pill is centred over its group and
// clamped inside the band, in both directions.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../../core/theme/z_tokens.dart';

/// The band: [hint] when nothing is selected, else the pill over the group
/// whose centre is [center] dp from the start edge.
class CompareTipBand extends StatelessWidget {
  const CompareTipBand({
    super.key,
    required this.hint,
    required this.semanticsLabel,
    this.line1,
    this.line2,
    this.center = 0,
  });

  final String hint;

  /// What the live region says: the tooltip's screen-reader label, or the hint.
  final String semanticsLabel;
  final String? line1;
  final String? line2;
  final double center;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    final minHeight = MediaQuery.textScalerOf(context).scale(56);
    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ConstrainedBox(
        key: const Key('compare-tip-band'),
        constraints: BoxConstraints(minHeight: minHeight),
        child: line1 == null
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  hint,
                  key: const Key('compare-tip-hint'),
                  style: ZType.caption.copyWith(color: c.textMuted),
                ),
              )
            : _TipPlacer(
                center: center,
                textDirection: Directionality.of(context),
                child: _Pill(line1: line1!, line2: line2),
              ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.line1, this.line2});
  final String line1;
  final String? line2;

  @override
  Widget build(BuildContext context) {
    final c = ZColors.of(context);
    return DecoratedBox(
      key: const Key('compare-tip'),
      decoration: BoxDecoration(
        color: c.text,
        borderRadius: BorderRadius.circular(ZRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: ZSpacing.md,
          vertical: ZSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              line1,
              key: const Key('compare-tip-line1'),
              style: ZType.label.copyWith(
                color: c.bg,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (line2 != null)
              Text(
                line2!,
                key: const Key('compare-tip-line2'),
                style: ZType.caption.copyWith(
                  color: c.bg.withValues(alpha: .85),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TipPlacer extends SingleChildRenderObjectWidget {
  const _TipPlacer({
    required this.center,
    required this.textDirection,
    required super.child,
  });

  final double center;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTipPlacer(center, textDirection);

  @override
  void updateRenderObject(BuildContext context, _RenderTipPlacer r) {
    r
      ..center = center
      ..textDirection = textDirection;
  }
}

class _RenderTipPlacer extends RenderShiftedBox {
  _RenderTipPlacer(this._center, this._textDirection) : super(null);

  double _center;
  TextDirection _textDirection;

  set center(double v) {
    if (v == _center) return;
    _center = v;
    markNeedsLayout();
  }

  set textDirection(TextDirection v) {
    if (v == _textDirection) return;
    _textDirection = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child!;
    child.layout(
      BoxConstraints(maxWidth: constraints.maxWidth),
      parentUsesSize: true,
    );
    size = constraints.constrain(Size(constraints.maxWidth, child.size.height));
    final room = size.width - child.size.width;
    var dx = (_center - child.size.width / 2)
        .clamp(0.0, room < 0 ? 0.0 : room)
        .toDouble();
    if (_textDirection == TextDirection.rtl) dx = room - dx;
    (child.parentData! as BoxParentData).offset = Offset(dx, 0);
  }
}
