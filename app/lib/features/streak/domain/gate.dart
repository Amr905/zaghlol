// T-392 (ADR-028): the local switch for the streak. Off, the close job writes
// nothing and the Home card (T-393) is hidden; written days are kept. Turning
// it off takes an app release.

abstract final class StreakGate {
  static const bool enabled = true;
}
