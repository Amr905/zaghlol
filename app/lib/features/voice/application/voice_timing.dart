// T-406: every voice-listening duration in one place, so they can be tuned
// later. The controller enforces these itself; the engine limits are only a
// backstop a little above them (the platform recogniser ends sessions on its
// own silence timeout, so passing them to the plugin alone is not enough).

/// After the mic opens the user has this long to start talking.
const Duration voiceStartWindow = Duration(seconds: 6);

/// A pause of up to this long while talking keeps listening.
const Duration voicePauseFor = Duration(seconds: 3);

/// The whole listening visit, restarts included.
const Duration voiceListenFor = Duration(seconds: 90);

/// No new words for this long during a visit shows the calm "still listening"
/// hint.
const Duration voicePauseHintAfter = Duration(milliseconds: 1500);

/// Gap before a quiet restart after the engine ended early.
const Duration voiceRestartGap = Duration(milliseconds: 200);

/// Engine-side backstops (above the user limits so the controller decides).
const Duration voiceEnginePauseFor = Duration(seconds: 5);
const Duration voiceEngineListenFor = Duration(seconds: 95);
