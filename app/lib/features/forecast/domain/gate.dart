// T-388 (ADR-028): the local switch of the forecast. A constant, not a
// remote flag: it behaves the same offline. Turning it off takes a release;
// the screen and the tight-day notice hide their entry points then.

abstract final class ForecastGate {
  static const bool enabled = true;
}
