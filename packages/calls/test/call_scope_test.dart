import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:amansi_realtime/testing.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/call_harness.dart';

void main() {
  late CallHarness harness;
  late FakeTopicConnection connection;

  setUp(() {
    harness = CallHarness();
    connection = harness.connection;
  });

  Future<ProviderContainer> pump(WidgetTester tester, {required bool? enabled, bool mayStart = false}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: harness.overrides,
        child: CallScope(enabled: enabled, mayStart: () async => mayStart, child: const SizedBox()),
      ),
    );
    await tester.pump();
    return ProviderScope.containerOf(tester.element(find.byType(SizedBox)));
  }

  const token = CallToken(platform: 'IOS', value: 'voip', environment: 'SANDBOX');

  testWidgets('a signed-in app registers its phone, follows calls and rings', (tester) async {
    final container = await pump(tester, enabled: true);
    harness.tokens.emit(token);
    await tester.pump();
    expect(harness.api.phones.single.value, 'voip');
    expect(connection.starts, 1);
    expect(container.read(callAvailabilityProvider)?.available, isTrue);

    harness.api.current = voiceCall(outgoing: false);
    connection.receive('{"type":"CALL_CHANGED","callId":"call-1","status":"RINGING"}');
    await tester.pump();
    await tester.pump();
    expect(container.read(callProvider)?.stage, CallStage.incoming);
    unawaited(container.read(callProvider.notifier).hangUp());
    await tester.pump();
  });

  testWidgets('a failed first question is asked again', (tester) async {
    harness.api.fail('availability');
    final container = await pump(tester, enabled: true);
    expect(container.read(callAvailabilityProvider), isNull);
    await tester.pump(const Duration(seconds: 10));
    expect(container.read(callAvailabilityProvider)?.available, isTrue);
    expect(connection.starts, 1);
  });

  testWidgets('a signed-out app does nothing', (tester) async {
    await pump(tester, enabled: false);
    expect(harness.api.requests, isEmpty);
    expect(harness.tokens.starts, 0);
  });

  testWidgets('a call can wake the app before its first screen is ready', (tester) async {
    await pump(tester, enabled: null, mayStart: true);
    expect(harness.api.requests, contains('active'));
  });

  testWidgets('an app that turns out to be signed out stops again', (tester) async {
    await pump(tester, enabled: null, mayStart: true);
    await pump(tester, enabled: false);
    expect(harness.tokens.stops, 1);
    expect(connection.stops, 1);
  });

  testWidgets('signing out ends the call, the phone and the live updates', (tester) async {
    final container = await pump(tester, enabled: true);
    unawaited(container.read(callProvider.notifier).start(conversationId: 'c-1', name: 'Moussa'));
    await tester.pump();
    await pump(tester, enabled: false);
    expect(harness.api.requests, contains('hang-up:call-1'));
    expect(harness.tokens.stops, 1);
    expect(container.read(callAvailabilityProvider), isNull);
    await tester.pump(CallController.endedStaysFor);
  });

  testWidgets('live updates pause in the background unless a call is running', (tester) async {
    final container = await pump(tester, enabled: true);
    void go(List<AppLifecycleState> states) => states.forEach(tester.binding.handleAppLifecycleStateChanged);
    const away = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
    const back = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];
    go(away);
    expect(connection.stops, 1);
    go(back);
    await tester.pump();
    expect(connection.starts, 2);
    unawaited(container.read(callProvider.notifier).start(conversationId: 'c-1', name: 'Moussa'));
    await tester.pump();
    go(away);
    expect(connection.stops, 1);
    go(back);
    unawaited(container.read(callProvider.notifier).hangUp());
    await tester.pump(CallController.endedStaysFor);
  });
}
