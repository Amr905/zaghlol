// T-409 (ADR-028, charts-plus §6): the local switch of the charts-plus UI.
// A constant, not a remote flag. It was off while the UI was built, so
// half-built UI could merge without users seeing it; T-421 (verification:
// flows, accessibility, benchmarks) turned it on. The read-model fixes and
// the Ask intents were never gated. Tests that want the old screens override
// `chartsPlusEnabledProvider` with false.

abstract final class ChartsPlusGate {
  static const bool enabled = true;
}
