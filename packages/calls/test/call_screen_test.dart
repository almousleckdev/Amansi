import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/call_harness.dart';

void main() {
  late CallHarness harness;
  late int settingsOpened;
  late int helpOpened;

  setUp(() {
    harness = CallHarness();
    settingsOpened = 0;
    helpOpened = 0;
  });

  Future<CallController> pump(WidgetTester tester, {String language = 'fr', bool help = false}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...harness.overrides,
          callSettingsProvider.overrideWithValue(() async => settingsOpened++),
          if (help) callHelpProvider.overrideWithValue(() => helpOpened++),
        ],
        child: MaterialApp(
          locale: Locale(language),
          supportedLocales: const [Locale('fr'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => CallOverlay(child: child!),
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );
    return ProviderScope.containerOf(tester.element(find.text('home'))).read(callProvider.notifier);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  VoiceCall connected({Duration talked = Duration.zero, Duration left = const Duration(seconds: 180)}) =>
      voiceCall(status: CallStatus.connected, connectedAt: callNow.subtract(talked), left: left);

  testWidgets('an outgoing call shows the name, that it rings and one red button', (tester) async {
    final calls = await pump(tester);
    unawaited(calls.start(conversationId: 'c-1', name: 'Moussa'));
    await settle(tester);
    expect(find.text('Moussa'), findsOneWidget);
    expect(find.text('Ça sonne…'), findsOneWidget);
    expect(find.byKey(CallControls.muteKey), findsNothing);
    await tester.tap(find.byKey(CallControls.endKey));
    await tester.pump();
    expect(find.text('Appel terminé'), findsOneWidget);
    await tester.pump(CallController.endedStaysFor);
    await tester.pump();
    expect(find.byType(CallScreen), findsNothing);
  });

  testWidgets('the hidden number is shown until the call is answered', (tester) async {
    harness.api.current = voiceCall(phone: '7******8');
    final calls = await pump(tester);
    unawaited(calls.start(conversationId: 'c-1', name: 'Moussa'));
    await settle(tester);
    expect(find.text('7******8'), findsOneWidget);
    harness.api.current = voiceCall(phone: '7******8', status: CallStatus.connected);
    calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connected));
    await settle(tester);
    expect(find.text('7******8'), findsNothing);
    unawaited(calls.hangUp());
    await tester.pump(CallController.endedStaysFor);
  });

  testWidgets('support is offered after a call nobody answered', (tester) async {
    harness.api.current = voiceCall();
    final calls = await pump(tester, help: true);
    unawaited(calls.start(conversationId: 'c-1', name: 'Awa'));
    await settle(tester);
    harness.api.current = voiceCall(status: CallStatus.ended, endReason: CallEndReason.missed);
    calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.ended));
    await settle(tester);
    await tester.pump(CallController.endedStaysFor);
    await tester.tap(find.byKey(CallControls.helpKey));
    await tester.pump();
    expect(helpOpened, 1);
    expect(find.byType(CallScreen), findsNothing);
  });

  testWidgets('support is not offered after hanging up', (tester) async {
    final calls = await pump(tester, help: true);
    unawaited(calls.start(conversationId: 'c-1', name: 'Awa'));
    await settle(tester);
    unawaited(calls.hangUp());
    await tester.pump();
    expect(find.byKey(CallControls.helpKey), findsNothing);
    await tester.pump(CallController.endedStaysFor);
  });

  testWidgets('a running call shows its length, mute and speaker', (tester) async {
    final semantics = tester.ensureSemantics();
    harness.api.current = connected(talked: const Duration(seconds: 65));
    final calls = await pump(tester, language: 'en');
    unawaited(calls.start(conversationId: 'c-1', name: 'Moussa'));
    await settle(tester);
    expect(find.text('01:05'), findsOneWidget);
    expect(find.text('home').hitTestable(), findsNothing);
    await tester.tap(find.byKey(CallControls.muteKey));
    await tester.tap(find.byKey(CallControls.speakerKey));
    await tester.pump();
    expect(harness.audio.muted, isTrue);
    expect(harness.audio.speaker, isTrue);
    expect(find.text('Unmute'), findsOneWidget);
    expect(find.bySemanticsLabel('Speaker'), findsOneWidget);
    unawaited(calls.hangUp());
    await tester.pump(CallController.endedStaysFor);
    semantics.dispose();
  });

  testWidgets('the last fifteen seconds are announced', (tester) async {
    harness.api.current = connected(left: const Duration(seconds: 15));
    final calls = await pump(tester, language: 'en');
    unawaited(calls.start(conversationId: 'c-1', name: 'Moussa'));
    await settle(tester);
    expect(find.text('The call ends in a few seconds'), findsOneWidget);
    unawaited(calls.hangUp());
    await tester.pump(CallController.endedStaysFor);
  });

  testWidgets('an incoming call on Android is answered from the app', (tester) async {
    harness.api.current = voiceCall(outgoing: false, name: 'Awa');
    final calls = await pump(tester);
    calls.ring('call-1');
    await settle(tester);
    expect(find.text('Awa'), findsOneWidget);
    expect(find.text('Refuser'), findsOneWidget);
    await tester.tap(find.byKey(CallControls.answerKey));
    await settle(tester);
    expect(harness.api.requests, contains('accept:call-1'));
    unawaited(calls.hangUp());
    await tester.pump(CallController.endedStaysFor);
  });

  testWidgets('an incoming call on iPhone is left to the iPhone screen', (tester) async {
    harness.phone.answersInApp = false;
    harness.api.current = voiceCall(outgoing: false);
    final calls = await pump(tester);
    calls.ring('call-1');
    await settle(tester);
    expect(find.byType(CallScreen), findsNothing);
    unawaited(calls.hangUp());
    await tester.pump();
  });

  testWidgets('a refused microphone explains and opens the settings', (tester) async {
    harness.microphone.allowed = false;
    harness.api.current = voiceCall(outgoing: false);
    final calls = await pump(tester);
    calls.ring('call-1');
    await settle(tester);
    unawaited(calls.answer());
    await settle(tester);
    expect(find.textContaining('Autorisez le micro'), findsOneWidget);
    await tester.tap(find.byKey(CallControls.settingsKey));
    await tester.pump();
    expect(settingsOpened, 1);
    expect(find.byType(CallScreen), findsNothing);
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    harness.api.current = connected(left: const Duration(seconds: 10));
    final calls = await pump(tester);
    unawaited(calls.start(conversationId: 'c-1', name: 'Mohamed Abdoulaye Coulibaly'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    unawaited(calls.hangUp());
    await tester.pump(CallController.endedStaysFor);
  });
}
