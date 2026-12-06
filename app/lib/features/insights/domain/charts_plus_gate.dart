// T-409 (ADR-028, charts-plus §6): the local switch of the charts-plus UI.
// A constant, not a remote flag. Off on `main` until the verification task
// turns it on, so half-built UI can merge without users seeing it. The
// read-model fixes and the Ask intents are not gated.

abstract final class ChartsPlusGate {
  static const bool enabled = false;
}
