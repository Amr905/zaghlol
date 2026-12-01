import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart';

/// Strength of a haptic tick.
enum ZHaptic { none, selection, light, medium }

/// Animation-synced haptic patterns (T-293, D-87). The beat table is in
/// `docs/02-design/08-mascot-motion-and-bank-logos.md` (Haptics) and in
/// `T-293.md`; [ZHaptics.timelineMs] reads the same table.
enum ZHapticPattern { payday, saved, oops, birdTap }

/// What a UI control is confirming (T-306, D-87). One role is one feel, the
/// same everywhere; the policy table is in
/// `docs/02-design/08-mascot-motion-and-bank-logos.md` (Haptics).
enum ZUiHaptic {
  /// Buttons, Add, acting icon buttons, tab change: one crisp click.
  tap,

  /// Chips, segments, pickers, slider steps: one light tick.
  selection,

  /// Switch or checkbox turned on: a tick.
  toggleOn,

  /// Switch or checkbox turned off: a click (feels different from on).
  toggleOff,

  /// Final Save / Submit / Done: the `saved` pattern.
  confirm,

  /// Tapping a destructive action (and its dialog confirm): one thud.
  warning,

  /// Validation failure or blocked action: the `oops` pattern.
  error,

  /// Long press that opens a menu or selection mode.
  longPress,
}

/// How hard one hit of a pattern is. Native maps it to TICK / CLICK / THUD
/// (Android) or sharpness (iOS); the Dart fallback maps it to
/// medium / heavy / heavy impact.
enum ZHapticStrength { tick, click, thud }

/// One beat of a pattern: when it fires and how strong it is.
class ZHapticHit {
  const ZHapticHit(this.atMs, this.strength, this.intensityPct);
  final int atMs;
  final ZHapticStrength strength;

  /// 1..100.
  final int intensityPct;
}

/// The one place haptic feedback is fired, so it is easy to tune or turn off.
/// [HapticFeedback] is a no-op on platforms without a haptic engine.
abstract final class ZHaptics {
  /// Set to false to silence every tick (e.g. from a future setting).
  static bool enabled = true;

  /// App-level "reduce motion" (FR-MAS-03). The OS setting is read too.
  static bool reduceMotion = false;

  /// Native pattern player (T-293). Plain channel: it carries beats only.
  static const MethodChannel channel = MethodChannel('app.zaghlol/haptics');

  static const Map<ZHapticPattern, List<ZHapticHit>> _table = {
    ZHapticPattern.payday: [
      ZHapticHit(0, ZHapticStrength.click, 70),
      ZHapticHit(140, ZHapticStrength.click, 76),
      ZHapticHit(260, ZHapticStrength.click, 82),
      ZHapticHit(360, ZHapticStrength.click, 90),
      ZHapticHit(450, ZHapticStrength.click, 96),
      ZHapticHit(700, ZHapticStrength.thud, 100),
      ZHapticHit(1300, ZHapticStrength.click, 75),
      ZHapticHit(1420, ZHapticStrength.tick, 70),
    ],
    ZHapticPattern.saved: [
      ZHapticHit(0, ZHapticStrength.click, 90),
      ZHapticHit(90, ZHapticStrength.click, 100),
    ],
    ZHapticPattern.oops: [
      ZHapticHit(0, ZHapticStrength.thud, 100),
      ZHapticHit(140, ZHapticStrength.thud, 100),
    ],
    ZHapticPattern.birdTap: [ZHapticHit(0, ZHapticStrength.click, 80)],
  };

  static const Map<ZUiHaptic, List<ZHapticHit>> _uiTable = {
    ZUiHaptic.tap: [ZHapticHit(0, ZHapticStrength.click, 70)],
    ZUiHaptic.selection: [ZHapticHit(0, ZHapticStrength.tick, 70)],
    ZUiHaptic.toggleOn: [ZHapticHit(0, ZHapticStrength.tick, 75)],
    ZUiHaptic.toggleOff: [ZHapticHit(0, ZHapticStrength.click, 75)],
    ZUiHaptic.confirm: [
      ZHapticHit(0, ZHapticStrength.click, 90),
      ZHapticHit(90, ZHapticStrength.click, 100),
    ],
    ZUiHaptic.warning: [ZHapticHit(0, ZHapticStrength.thud, 90)],
    ZUiHaptic.error: [
      ZHapticHit(0, ZHapticStrength.thud, 100),
      ZHapticHit(140, ZHapticStrength.thud, 100),
    ],
    ZUiHaptic.longPress: [ZHapticHit(0, ZHapticStrength.click, 85)],
  };

  /// The beats of a UI role.
  static List<ZHapticHit> uiHits(ZUiHaptic r) => _uiTable[r]!;

  /// The same role (or the pattern it shares) inside this window plays once.
  static const Duration debounce = Duration(milliseconds: 80);

  /// Clock for the debounce; tests replace it.
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;
  static final Map<String, DateTime> _last = {};

  /// Clears the debounce memory (tests).
  @visibleForTesting
  static void resetDebounce() => _last.clear();

  static bool _debounced(String key) {
    final now = clock();
    final prev = _last[key];
    if (prev != null && now.difference(prev) < debounce) return true;
    _last[key] = now;
    return false;
  }

  /// Plays the haptic of a UI [role]. No-op when haptics are off. Reduce
  /// motion does not mute it (these are feedback, not animation). The same
  /// role within [debounce] plays once; [ZUiHaptic.confirm] / [error] share
  /// their key with the `saved` / `oops` patterns, so a Save button and the
  /// saved toast never stack.
  static Future<void> ui(ZUiHaptic role) async {
    _seq++;
    if (!enabled) return;
    final key = switch (role) {
      ZUiHaptic.confirm => ZHapticPattern.saved.name,
      ZUiHaptic.error => ZHapticPattern.oops.name,
      _ => role.name,
    };
    if (_debounced(key)) return;
    await _playBeats(_uiTable[role]!);
  }

  static int _seq = 0;

  /// Runs [handler], then plays [role] only if the handler (or anything else)
  /// played no [ui] / [play] haptic meanwhile. The role is a fallback: a
  /// screen's own role replaces it, so a failed save never feels like success.
  ///
  /// A sync handler decides one frame later (no timer). If it returns a
  /// [Future] this awaits it: success plays [role] (unless something played),
  /// a throw plays [ZUiHaptic.error] (unless something played) and is not
  /// rethrown here beyond what the handler already handled: the error is
  /// reported to the zone so `PlatformDispatcher.onError` still sees it.
  ///
  /// `_seq` is global: any unrelated haptic in the window (e.g. a mascot
  /// `oops`) also cancels the default. Harmless by design.
  static void withDefault(ZUiHaptic? role, FutureOr<void> Function()? handler) {
    final before = _seq;
    Object? result;
    try {
      result = handler?.call();
    } catch (_) {
      if (_seq == before) unawaited(ui(ZUiHaptic.error));
      rethrow;
    }
    final pending = result;
    if (pending is Future) {
      unawaited(() async {
        var failed = false;
        (Object, StackTrace)? error;
        try {
          await pending;
        } catch (e, st) {
          failed = true;
          error = (e, st);
        }
        if (_seq == before && failed) unawaited(ui(ZUiHaptic.error));
        // Keep the failure visible (PlatformDispatcher.onError diag event).
        if (error != null) Zone.current.handleUncaughtError(error.$1, error.$2);
        if (_seq != before) return;
        if (failed) {
        } else if (role != null) {
          unawaited(ui(role));
        }
      }());
      return;
    }
    if (role == null) return;
    if (_seq != before) return;
    // One frame later, so a handler that plays right after a microtask hop
    // still supersedes the default. No timer: nothing is left pending.
    final b = SchedulerBinding.instance;
    b.addPostFrameCallback((_) {
      if (_seq == before) unawaited(ui(role));
    });
    b.scheduleFrame();
  }

  /// Switch / checkbox change: [ZUiHaptic.toggleOn] or [ZUiHaptic.toggleOff].
  static Future<void> toggle(bool on) =>
      ui(on ? ZUiHaptic.toggleOn : ZUiHaptic.toggleOff);

  /// The beats of [p].
  static List<ZHapticHit> hits(ZHapticPattern p) => _table[p]!;

  /// Hit offsets in ms, for syncing animation beats.
  static List<int> timelineMs(ZHapticPattern p) => [
    for (final h in _table[p]!) h.atMs,
  ];

  /// Plays [p]. No-op when haptics are off. With reduce motion (app toggle,
  /// the [reduceMotion] argument or the OS setting) only one light tick fires.
  /// Never throws: a missing or failing native side falls back to Flutter's
  /// [HapticFeedback] on a timer.
  static Future<void> play(ZHapticPattern p, {bool? reduceMotion}) async {
    _seq++;
    if (!enabled) return;
    if (p == ZHapticPattern.saved || p == ZHapticPattern.oops) {
      if (_debounced(p.name)) return;
    }
    final reduce =
        reduceMotion ??
        (ZHaptics.reduceMotion ||
            PlatformDispatcher
                .instance
                .accessibilityFeatures
                .disableAnimations);
    if (reduce) {
      fire(ZHaptic.light);
      return;
    }
    await _playBeats(_table[p]!);
  }

  static Future<void> _playBeats(List<ZHapticHit> beats) async {
    var played = false;
    try {
      played =
          await channel.invokeMethod<bool>('play', {
            'hits': [
              for (final h in beats) [h.atMs, h.strength.index, h.intensityPct],
            ],
          }) ??
          false;
    } on MissingPluginException {
      played = false;
    } on PlatformException {
      played = false;
    }
    if (!played) await _fallback(beats);
  }

  static Future<void> _fallback(List<ZHapticHit> beats) async {
    var last = 0;
    for (final h in beats) {
      if (!enabled) return;
      final wait = h.atMs - last;
      if (wait > 0) await Future<void>.delayed(Duration(milliseconds: wait));
      last = h.atMs;
      switch (h.strength) {
        // Light impacts are too weak to feel (T-300), so tick starts at medium.
        case ZHapticStrength.tick:
          unawaited(HapticFeedback.mediumImpact());
        case ZHapticStrength.click:
          unawaited(HapticFeedback.heavyImpact());
        case ZHapticStrength.thud:
          unawaited(HapticFeedback.heavyImpact());
      }
    }
  }

  // The helpers below are the pre-T-306 API. They now play the matching
  // role through [ui], so the 43 existing call sites feel the same as the
  // new ones. New code calls [ui] with an explicit role.

  /// Tab switches, toggles, chips. Same as [ZUiHaptic.selection].
  static void selection() => unawaited(ui(ZUiHaptic.selection));

  /// Plain taps: tiles, secondary buttons, undo. Same as [ZUiHaptic.tap].
  static void light() => unawaited(ui(ZUiHaptic.tap));

  /// Add button, save and confirm. Same as [ZUiHaptic.tap].
  static void medium() => unawaited(ui(ZUiHaptic.tap));

  static void fire(ZHaptic kind) {
    switch (kind) {
      case ZHaptic.none:
        break;
      case ZHaptic.selection:
        selection();
      case ZHaptic.light:
        light();
      case ZHaptic.medium:
        medium();
    }
  }

  /// Wraps [onChanged] for a Switch so a flip ticks once (on / off differ).
  static ValueChanged<bool>? onToggle(ValueChanged<bool>? onChanged) =>
      onChanged == null
      ? null
      : (v) {
          unawaited(toggle(v));
          onChanged(v);
        };
}
