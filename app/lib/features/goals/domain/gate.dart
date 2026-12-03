// T-386 (ADR-028): the local switch for savings goals. Off, set-aside reads
// zero everywhere (Home never shows a figure the user cannot explain) and the
// data is kept. Turning it off takes an app release.

abstract final class GoalsGate {
  static const bool enabled = true;
}
