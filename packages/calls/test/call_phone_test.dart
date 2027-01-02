import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:flutter/services.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('the phone says which Apple push server it uses', () async {
    const channel = MethodChannel('amansi/calls');
    addTearDown(() => binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => call.method == 'pushEnvironment' ? 'SANDBOX' : null,
    );

    expect(await ApplePushEnvironment.current(), 'SANDBOX');
  });

  test('Android call notices speak the language of the app and never show a number', () {
    final notice = androidCallNotice('call-1', strings: CallStrings.forLanguage('fr'));
    expect(notice.nameCaller, 'Appel Naddina');
    expect(notice.handle, 'Appel Naddina');
    expect(notice.android?.textAccept, 'Répondre');
    expect(notice.missedCallNotification?.showNotification, isFalse);
  });

  test('Android buttons become call events', () {
    const notice = CallKitParams(id: 'call-1');
    CallPhoneEventType? typeOf(CallEvent event) => AndroidCallPhone.callPhoneEventOf(event)?.type;
    expect(typeOf(const CallEventActionCallAccept(notice)), CallPhoneEventType.answered);
    expect(typeOf(const CallEventActionCallDecline(notice)), CallPhoneEventType.declined);
    expect(typeOf(const CallEventActionCallEnded(notice)), CallPhoneEventType.ended);
    expect(AndroidCallPhone.callPhoneEventOf(null), isNull);
  });

  test('a push while the app is open rings or updates the call', () async {
    final pushes = StreamController<Map<String, dynamic>>();
    final phone = AndroidCallPhone(language: () => 'fr', pushes: pushes.stream, buttons: const Stream.empty());
    final events = <CallPhoneEvent>[];
    phone.events.listen(events.add);
    pushes
      ..add({'type': 'INCOMING_CALL', 'callId': 'call-1'})
      ..add({'type': 'CALL_ENDED', 'callId': 'call-1'})
      ..add({'type': 'CHAT_MESSAGE'});
    await pumpEventQueue();
    expect(events.map((event) => event.type), [CallPhoneEventType.incoming, CallPhoneEventType.changed]);
  });

  test('declining while the app is closed tells the server, answering does not', () async {
    const notice = CallKitParams(id: 'call-1');
    final api = FakeCallApi();
    await rejectCallInBackground(
      const CallEventActionCallAccept(notice),
      ProviderContainer(overrides: [callApiProvider.overrideWithValue(api)]),
    );
    expect(api.requests, isEmpty);
    await rejectCallInBackground(
      const CallEventActionCallDecline(notice),
      ProviderContainer(overrides: [callApiProvider.overrideWithValue(api)]),
    );
    expect(api.requests, ['reject:call-1']);
  });

  test('call pushes are recognised and other pushes are left alone', () {
    final now = DateTime.utc(2026, 12, 28, 12);
    final push = CallPush.of({'type': 'INCOMING_CALL', 'callId': 'call-1', 'expiresAt': '2026-12-28T12:00:30Z'})!;
    expect(push.rings, isTrue);
    expect(push.ringFor(now), const Duration(seconds: 30));
    expect(push.ringFor(now.subtract(const Duration(hours: 1))), CallController.ringsAtMost);
    expect(CallPush.of({'type': 'CALL_ENDED', 'callId': 'call-1'})?.rings, isFalse);
    expect(CallPush.of({'type': 'CHAT_MESSAGE', 'callId': 'call-1'}), isNull);
    expect(CallPush.of({'type': 'INCOMING_CALL'}), isNull);
  });

  test('the iPhone bridge passes tokens, call events and audio on', () async {
    final bridge = AppleCallBridge();
    final tokens = <CallToken>[];
    final events = <CallPhoneEvent>[];
    bridge.tokens.listen(tokens.add);
    bridge.events.listen(events.add);
    Future<void> native(String method, Map<String, Object?> content) =>
        binding.defaultBinaryMessenger.handlePlatformMessage(
          'amansi/calls',
          const StandardMethodCodec().encodeMethodCall(MethodCall(method, content)),
          (_) {},
        );
    await native('token', {'token': 'abc', 'environment': 'PRODUCTION'});
    await native('call', {'type': 'answered', 'callId': 'call-1'});
    await native('call', {'type': 'something new', 'callId': 'call-1'});
    await native('audio', {'active': true});
    await pumpEventQueue();
    expect(tokens.single.environment, 'PRODUCTION');
    expect(events.single.type, CallPhoneEventType.answered);
    expect(bridge.isAudioActive, isTrue);
  });
}
