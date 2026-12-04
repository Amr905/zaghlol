// T-394 (ADR-028): the local switch for the monthly recap. Off, nothing is
// built and no notification is scheduled; recaps already stored are kept.
// Turning it off takes an app release.

abstract final class RecapGate {
  static const bool enabled = true;
}
