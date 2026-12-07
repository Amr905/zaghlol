// T-406: listening limits and quiet restarts. Time is driven with
// tester.pump; the recognizer is the scripted FakeSpeech. Synthetic phrases.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zaghlol/core/l10n/date_format.dart';
import 'package:zaghlol/features/voice/application/speech_port.dart';
import 'package:zaghlol/features/voice/application/voice_timing.dart';

import 'voice_harness.dart';

const _empty = "I didn't catch an amount";
Duration _s(int n) => Duration(seconds: n);

void main() {
  setUpAll(initDateFormatting);

  test('durations are the PO values', () {
    expect(voiceStartWindow, _s(6));
    expect(voicePauseFor, _s(3));
    expect(voicePauseHintAfter, const Duration(milliseconds: 1500));
    expect(voiceEnginePauseFor, _s(5));
    expect(voiceListenFor, _s(90));
  });

  voiceTest('5 s of silence still listens, 7 s ends with no speech', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    await t.pump(_s(5));
    expect(find.text('Tell me what you paid'), findsOneWidget);
    expect(find.text(_empty), findsNothing);
    await t.pump(_s(2));
    await t.pumpAndSettle();
    expect(find.text(_empty), findsOneWidget);
  });

  voiceTest('engine ends after 2 s of talking: restarted, parts joined', (
    t,
  ) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump(_s(2));
    r.speech.end();
    await t.pump(const Duration(milliseconds: 300));
    expect(r.speech.onDeviceCalls.length, 2);
    expect(find.textContaining('خضار ٥٠ جنيه'), findsOneWidget);
    r.speech.say('قهوة ٣٠ جنيه');
    await t.pump();
    expect(find.textContaining('«خضار ٥٠ جنيه قهوة ٣٠ جنيه»'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('voice-done')));
    await t.pumpAndSettle();
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Dining'), findsOneWidget);
    expect(r.speech.stops, 1);
  });

  voiceTest('a 2.5 s pause keeps listening, then the hint shows', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump();
    expect(find.text('Listening…'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 2500));
    expect(find.text('Still listening, take your time'), findsOneWidget);
    expect(find.byKey(const ValueKey('voice-done')), findsOneWidget);
    r.speech.say('خضار ٥٠ جنيه ونص');
    await t.pump();
    expect(find.text('Listening…'), findsOneWidget);
  });

  voiceTest('repeated identical partials do not keep a silent session', (
    t,
  ) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    for (var i = 0; i < 3; i++) {
      await t.pump(_s(1));
      r.speech.say('خضار ٥٠ جنيه');
    }
    await t.pump(_s(1));
    await t.pumpAndSettle();
    expect(find.text('Groceries'), findsOneWidget);
  });

  voiceTest('an empty final result keeps the words already heard', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump();
    r.speech.say('', isFinal: true);
    await t.pump();
    expect(find.textContaining('خضار ٥٠ جنيه'), findsOneWidget);
  });

  voiceTest('the 6 s window starts after start() returns', (t) async {
    final gate = Completer<void>();
    final r = VoiceRig(speech: FakeSpeech()..startGate = gate);
    await r.pump(t);
    await t.pump(_s(10)); // permission dialog still open
    expect(find.text(_empty), findsNothing);
    gate.complete();
    await t.pump();
    await t.pump(_s(5));
    expect(find.text(_empty), findsNothing);
    await t.pump(_s(2));
    await t.pumpAndSettle();
    expect(find.text(_empty), findsOneWidget);
  });

  voiceTest('a 3.5 s pause after talking ends and parses', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump(const Duration(milliseconds: 2500));
    expect(find.byKey(const ValueKey('voice-done')), findsOneWidget);
    await t.pump(_s(1));
    await t.pumpAndSettle();
    expect(find.text('Groceries'), findsOneWidget);
    expect(r.speech.stops, 1);
  });

  voiceTest('90 s cap ends a session that keeps talking', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    for (var i = 0; i < 39; i++) {
      r.speech.say('خضار ٥٠ جنيه');
      await t.pump(_s(2));
      r.speech.end();
      await t.pump(const Duration(milliseconds: 250));
      expect(find.byKey(const ValueKey('voice-done')), findsOneWidget);
    }
    // 39 x 2.25 s = 87.75 s: still listening; the cap lands at 90 s.
    await t.pump(_s(3));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('voice-done')), findsNothing);
    expect(find.textContaining('I understood 39 items'), findsOneWidget);
    expect(r.speech.stops, 1);
  });

  voiceTest('Done stops at once and a late engine end changes nothing', (
    t,
  ) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('voice-done')));
    await t.pumpAndSettle();
    expect(r.speech.stops, 1);
    r.speech.end();
    await t.pump(_s(1));
    expect(r.speech.onDeviceCalls.length, 1);
    expect(find.text('Groceries'), findsOneWidget);
  });

  voiceTest('closing the screen cancels pending restarts', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump();
    r.speech.end();
    await t.tap(find.byIcon(Icons.close));
    await t.pump(_s(1));
    await t.pumpAndSettle();
    expect(r.speech.onDeviceCalls.length, lessThanOrEqualTo(2));
  });

  voiceTest('app pause stops restarts and parses what was heard', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.say('خضار ٥٠ جنيه');
    await t.pump();
    r.speech.end();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await t.pump(_s(1));
    await t.pump(_s(1));
    await t.pumpAndSettle();
    expect(r.speech.onDeviceCalls.length, 1);
    expect(find.textContaining('I understood 1 item'), findsOneWidget);
  });

  voiceTest('a permission error never restarts', (t) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.fail(SpeechError.permissionDenied);
    await t.pump(_s(2));
    await t.pumpAndSettle();
    expect(r.speech.onDeviceCalls.length, 1);
    expect(find.text('Open settings'), findsOneWidget);
  });

  voiceTest('a restart makes no sound: no extra cancel, one listening UI', (
    t,
  ) async {
    final r = VoiceRig();
    await r.pump(t);
    r.speech.end();
    await t.pump(const Duration(milliseconds: 300));
    expect(r.speech.cancels, 0);
    expect(find.text('Tell me what you paid'), findsOneWidget);
  });

  for (final lang in ['en', 'ar']) {
    voiceTest('$lang: Done button and pause hint render', (t) async {
      final r = VoiceRig();
      await r.pump(t, locale: Locale(lang));
      r.speech.say(lang == 'ar' ? 'خضار ٥٠ جنيه' : 'veg 50');
      await t.pump(_s(2));
      expect(find.byKey(const ValueKey('voice-done')), findsOneWidget);
      expect(find.text(lang == 'ar' ? 'خلصت' : 'Done'), findsOneWidget);
      expect(
        find.text(
          lang == 'ar'
              ? 'لسه بسمعك، خد وقتك'
              : 'Still listening, take your time',
        ),
        findsOneWidget,
      );
    });
  }
}
