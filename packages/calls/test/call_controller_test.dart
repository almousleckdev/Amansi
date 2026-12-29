import 'dart:async';

import 'package:amansi_calls/amansi_calls.dart';
import 'package:amansi_calls/testing.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/call_harness.dart';

void main() {
  late CallHarness harness;

  setUp(() => harness = CallHarness());

  VoiceCall at(
    Duration elapsed,
    CallStatus status, {
    bool outgoing = true,
    CallEndReason? reason,
    bool absent = false,
  }) => voiceCall(
    outgoing: outgoing,
    status: status,
    endReason: reason,
    serverTime: callNow.add(elapsed),
    left: status == CallStatus.connected ? const Duration(seconds: 180) : const Duration(seconds: 20),
    reconnecting: absent,
  );

  test('an outgoing call rings, connects and ends when the other person hangs up', () {
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.start(conversationId: 'c-1', name: 'Moussa').then((value) => problem = value);
      expect(container.read(callProvider)?.stage, CallStage.calling);
      time.flushMicrotasks();
      expect(problem, isNull);
      expect(container.read(callProvider)?.stage, CallStage.ringing);
      expect(harness.phone.actions, ['outgoing:call-1:Moussa']);
      expect(harness.audio.open, isFalse);

      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.connecting);
      expect(harness.audio.joined, ['join']);

      harness.api.current = at(Duration.zero, CallStatus.connected);
      harness.audio.emit(CallAudioState.joined);
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.connected);
      expect(container.read(callProvider)?.connectedAt, callNow);
      expect(harness.phone.actions, contains('connected:call-1'));

      harness.api.current = voiceCall(status: CallStatus.ended);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.ended));
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.ended);
      expect(harness.audio.open, isFalse);
      expect(harness.phone.actions.last, 'end:call-1');

      time.elapse(CallController.endedStaysFor);
      expect(container.read(callProvider), isNull);
    });
  });

  test('the caller hears it ring until the other person answers', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      expect(harness.tone.playing, isFalse);
      time.flushMicrotasks();
      expect(harness.tone.playing, isTrue);
      expect(harness.audio.preparations, 1);

      calls.setSpeaker(true);
      time.flushMicrotasks();
      expect(harness.tone.speaker, isTrue);
      expect(harness.tone.plays, 1);

      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      expect(harness.tone.playing, isFalse);
    });
  });

  test('hanging up stops the ringing sound, and an incoming call has none', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      calls.hangUp();
      time.flushMicrotasks();
      expect(harness.tone.playing, isFalse);
      time.elapse(CallController.endedStaysFor);

      harness.api.current = voiceCall(id: 'call-2', outgoing: false);
      calls.ring('call-2');
      time.flushMicrotasks();
      expect(harness.tone.plays, 1);
    });
  });

  test('the caller waits in the room and speaks at once when the other person answers', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      expect(harness.audio.waiting, ['join']);
      expect(harness.audio.joined, isEmpty);

      harness.api.fail('call', times: 1);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      expect(harness.audio.joined, ['join']);
      expect(harness.api.requests.where((request) => request == 'join-key:call-1'), hasLength(1));
      expect(harness.tone.playing, isFalse);
      expect(container.read(callProvider)?.stage, CallStage.connecting);
    });
  });

  test('without a waiting room the caller still joins after the answer', () {
    harness.api.fail('join-key', status: 409);
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      expect(harness.audio.waiting, isEmpty);
      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      expect(harness.audio.joined, ['join']);
    });
  });

  test('hearing the other person shows the call as connected before the server says so', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      harness.audio.emit(CallAudioState.heard);
      expect(container.read(callProvider)?.stage, CallStage.connected);
      expect(container.read(callProvider)?.connectedAt, callNow);
      time.flushMicrotasks();
      harness.api.current = at(Duration.zero, CallStatus.connected);
      time.elapse(CallController.checkEveryWhileConnecting);
      expect(harness.phone.actions, contains('connected:call-1'));
    });
  });

  test('an answered call is followed every second until both can talk', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.connecting));
      time.flushMicrotasks();
      harness.api.current = at(Duration.zero, CallStatus.connected);
      time.elapse(CallController.checkEveryWhileConnecting);
      expect(container.read(callProvider)?.stage, CallStage.connected);
    });
  });

  test('without live updates the call is still followed by asking the server', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.api.current = voiceCall(status: CallStatus.ended, endReason: CallEndReason.rejected);
      time.elapse(CallController.checkEvery);
      expect(container.read(callProvider)?.endReason, CallEndReason.rejected);
    });
  });

  test('a conversation that never opens is given up as a network problem', () {
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.startIn(() => Completer<String>().future, name: 'Moussa').then((value) => problem = value);
      time.elapse(CallController.conversationOpensWithin);
      expect(problem, CallProblem.network);
      expect(container.read(callProvider), isNull);
    });
  });

  test('an unreadable answer closes the call and is reported', () {
    final reported = <Object>[];
    final before = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.exception);
    addTearDown(() => FlutterError.onError = before);
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.startIn(() async => throw const FormatException('html'), name: 'Moussa').then((value) => problem = value);
      time.flushMicrotasks();
      expect(problem, CallProblem.network);
      expect(container.read(callProvider), isNull);
      expect(reported.single, isFormatException);
    });
  });

  test('hanging up while the conversation opens starts no call, and the next press does', () {
    harness.run((time, container, calls) {
      final first = Completer<String>();
      calls.startIn(() => first.future, name: 'Moussa');
      time.flushMicrotasks();
      calls.hangUp();
      time.elapse(CallController.endedStaysFor);
      calls.startIn(() async => 'c-2', name: 'Moussa');
      time.flushMicrotasks();
      first.complete('c-1');
      time.flushMicrotasks();
      expect(harness.api.requests.where((request) => request.startsWith('start')), ['start:c-2']);
      expect(container.read(callProvider)?.stage, CallStage.ringing);
    });
  });

  test('a call that arrives while the conversation cannot open rings', () {
    harness.run((time, container, calls) {
      calls.startIn(() => Completer<String>().future, name: 'Moussa');
      time.flushMicrotasks();
      harness.api.current = voiceCall(id: 'call-2', outgoing: false);
      calls.ring('call-2');
      time.elapse(CallController.conversationOpensWithin);
      expect(container.read(callProvider)?.callId, 'call-2');
      expect(container.read(callProvider)?.stage, CallStage.incoming);
    });
  });

  test('a refused microphone starts no call', () {
    harness.microphone.allowed = false;
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.start(conversationId: 'c-1', name: 'Moussa').then((value) => problem = value);
      time.flushMicrotasks();
      expect(problem, CallProblem.microphoneRefused);
      expect(container.read(callProvider), isNull);
      expect(harness.api.requests, isEmpty);
    });
  });

  test('a call the server refuses closes and says why', () {
    harness.api.fail('start', status: 409, code: 'CALL_BUSY');
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.start(conversationId: 'c-1', name: 'Moussa').then((value) => problem = value);
      time.flushMicrotasks();
      expect(problem, CallProblem.busy);
      expect(container.read(callProvider), isNull);
      expect(harness.api.requests.where((request) => request.startsWith('start')), hasLength(1));
    });
  });

  test('a weak network repeats the same request with the same id', () {
    harness.api.fail('start', times: 2);
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.elapse(const Duration(seconds: 2));
      expect(harness.api.clientCallIds, hasLength(3));
      expect(harness.api.clientCallIds.toSet(), hasLength(1));
      expect(container.read(callProvider)?.stage, CallStage.ringing);
    });
  });

  test('hanging up before the server answered also ends the call on the server', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      calls.hangUp();
      time.flushMicrotasks();
      expect(container.read(callProvider), isNull);
      expect(
        harness.api.requests.where((request) => request.startsWith('start')).length,
        harness.api.requests.where((request) => request == 'hang-up:call-1').length,
      );
      expect(harness.audio.open, isFalse);
    });
  });

  test('hanging up leaves at once even without network', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.api.fail('hang-up', times: 9);
      calls.hangUp();
      expect(container.read(callProvider)?.stage, CallStage.ended);
      time.elapse(const Duration(seconds: 10));
      expect(container.read(callProvider), isNull);
      expect(harness.api.requests.where((request) => request == 'hang-up:call-1'), hasLength(3));
    });
  });

  test('an incoming call rings once for a push and a live update, with the name', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      harness.phone.emit(CallPhoneEventType.incoming, 'call-1');
      calls.onLive(const CallLiveEvent(callId: 'call-1', status: CallStatus.ringing));
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.incoming);
      expect(container.read(callProvider)?.name, 'Moussa');
      expect(harness.phone.actions, ['incoming:call-1:Moussa:45']);
    });
  });

  test('answering joins with the key of the answer', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.phone.emit(CallPhoneEventType.answered, 'call-1');
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.connecting);
      expect(harness.audio.joined, ['from-accept']);
      expect(harness.api.requests.where((request) => request.startsWith('accept')), hasLength(1));
    });
  });

  test('answering in the app also answers on the phone', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      calls.answer();
      calls.answer();
      time.flushMicrotasks();
      expect(harness.phone.actions, contains('answered:call-1'));
      expect(harness.api.requests.where((request) => request.startsWith('accept')), hasLength(1));
    });
  });

  test('answering without a microphone declines and explains', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.microphone.allowed = false;
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.phone.emit(CallPhoneEventType.answered, 'call-1');
      time.elapse(const Duration(seconds: 30));
      expect(harness.api.requests, contains('reject:call-1'));
      expect(container.read(callProvider)?.problem, CallProblem.microphoneRefused);
      calls.dismiss();
      expect(container.read(callProvider), isNull);
    });
  });

  test('declining tells the server and closes at once', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.phone.emit(CallPhoneEventType.declined, 'call-1');
      expect(container.read(callProvider), isNull);
      time.flushMicrotasks();
      expect(harness.api.requests, contains('reject:call-1'));
      harness.phone.emit(CallPhoneEventType.declined, 'call-1');
      time.flushMicrotasks();
      expect(harness.api.requests.where((request) => request == 'reject:call-1'), hasLength(1));
    });
  });

  test('a call cancelled while ringing stops ringing without an end screen', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.api.current = voiceCall(outgoing: false, status: CallStatus.ended, endReason: CallEndReason.cancelled);
      time.elapse(CallController.checkEvery);
      expect(container.read(callProvider), isNull);
      expect(harness.phone.actions.last, 'end:call-1');
    });
  });

  test('a late push of a call that is over is closed again', () {
    harness.api.current = voiceCall(outgoing: false, status: CallStatus.ended);
    harness.run((time, container, calls) {
      harness.phone.emit(CallPhoneEventType.incoming, 'call-1');
      time.flushMicrotasks();
      harness.phone.actions.clear();
      harness.phone.emit(CallPhoneEventType.incoming, 'call-1');
      time.flushMicrotasks();
      expect(harness.phone.actions, ['end:call-1']);
      expect(container.read(callProvider), isNull);
    });
  });

  test('ringing stops by itself when the server cannot be reached', () {
    harness.api.fail('call', times: 100);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.elapse(const Duration(seconds: 44));
      expect(container.read(callProvider), isNotNull);
      time.elapse(const Duration(seconds: 12));
      expect(container.read(callProvider), isNull);
      expect(harness.phone.actions, contains('end:call-1'));
    });
  });

  test('a push that the call is over stops the ringing', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.api.current = voiceCall(outgoing: false, status: CallStatus.ended, endReason: CallEndReason.cancelled);
      harness.phone.emit(CallPhoneEventType.changed, 'call-1');
      time.flushMicrotasks();
      expect(container.read(callProvider), isNull);
      harness.phone.emit(CallPhoneEventType.changed, 'call-2');
      expect(harness.phone.actions.last, 'end:call-2');
      calls.ring('call-2');
      expect(container.read(callProvider), isNull);
    });
  });

  test('when both people call at once the second phone rings instead of showing busy', () {
    harness.api
      ..fail('start', status: 409, code: 'CALL_BUSY')
      ..current = voiceCall(id: 'theirs', outgoing: false);
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.start(conversationId: 'c-1', name: 'Moussa').then((value) => problem = value);
      harness.phone.emit(CallPhoneEventType.incoming, 'theirs');
      time.flushMicrotasks();
      expect(problem, isNull);
      expect(container.read(callProvider)?.stage, CallStage.incoming);
      expect(container.read(callProvider)?.callId, 'theirs');
      expect(harness.phone.actions, isNot(contains('end:theirs')));
    });
  });

  test('a busy answer looks for a call that is ringing here', () {
    harness.api
      ..fail('start', status: 409, code: 'CALL_BUSY')
      ..live = voiceCall(id: 'theirs', outgoing: false)
      ..current = voiceCall(id: 'theirs', outgoing: false);
    harness.run((time, container, calls) {
      CallProblem? problem;
      calls.start(conversationId: 'c-1', name: 'Moussa').then((value) => problem = value);
      time.flushMicrotasks();
      expect(problem, isNull);
      expect(container.read(callProvider)?.stage, CallStage.incoming);
    });
  });

  test('answering a call wins over an outgoing call that has not started', () {
    harness.api.current = voiceCall(id: 'theirs', outgoing: false);
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      harness.phone.emit(CallPhoneEventType.incoming, 'theirs');
      harness.phone.emit(CallPhoneEventType.answered, 'theirs');
      time.flushMicrotasks();
      expect(harness.api.requests, contains('accept:theirs'));
      expect(container.read(callProvider)?.callId, 'theirs');
    });
  });

  test('a call taken up after a restart is given back to the phone before the sound', () {
    harness.api.live = at(Duration.zero, CallStatus.connected);
    harness.api.current = harness.api.live!;
    harness.run((time, container, calls) {
      calls.restore();
      time.flushMicrotasks();
      expect(harness.phone.actions.take(2), ['outgoing:call-1:Moussa', 'connected:call-1']);
      expect(harness.audio.joined, hasLength(1));
    });
  });

  test('the phone keeps the microphone only after it was allowed', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.microphone.allowed = false;
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      calls.answer();
      time.flushMicrotasks();
      expect(harness.phone.actions, isNot(contains('answered:call-1')));
    });
  });

  test('an answer whose microphone question cannot be shown is declined in time', () {
    harness.api.current = voiceCall(outgoing: false);
    harness.microphone.silent = true;
    harness.run((time, container, calls) {
      calls.ring('call-1');
      time.flushMicrotasks();
      harness.phone.emit(CallPhoneEventType.answered, 'call-1');
      time.elapse(CallController.microphoneAnswerWithin);
      expect(harness.api.requests, contains('reject:call-1'));
    });
  });

  test('another call never disturbs the one in progress', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.phone.emit(CallPhoneEventType.incoming, 'call-2');
      calls.onLive(const CallLiveEvent(callId: 'call-3', status: CallStatus.ringing));
      time.flushMicrotasks();
      expect(container.read(callProvider)?.callId, 'call-1');
      expect(harness.phone.actions, contains('end:call-2'));
    });
  });

  test('a lost connection shows reconnecting and joins again with a new key', () {
    harness.run((time, container, calls) {
      harness.api.current = at(Duration.zero, CallStatus.connected);
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.audio.emit(CallAudioState.joined);
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.connected);

      harness.audio.emit(CallAudioState.reconnecting);
      expect(container.read(callProvider)?.stage, CallStage.reconnecting);
      harness.audio.emit(CallAudioState.lost);
      time.flushMicrotasks();
      expect(harness.audio.joined, hasLength(2));
      harness.audio.emit(CallAudioState.joined);
      expect(container.read(callProvider)?.stage, CallStage.connected);
    });
  });

  test('audio that cannot open is tried again', () {
    harness.audio.failures = 1;
    harness.run((time, container, calls) {
      harness.api.current = voiceCall(status: CallStatus.connecting);
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.elapse(CallController.checkEvery);
      expect(harness.audio.joined, hasLength(1));
    });
  });

  test('the call ends on the phone after the time limit even without network', () {
    harness.run((time, container, calls) {
      harness.api.current = at(Duration.zero, CallStatus.connected);
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      harness.api.fail('call', times: 1000);
      time.elapse(const Duration(seconds: 180));
      expect(container.read(callProvider)?.isLive, isTrue);
      time.elapse(const Duration(seconds: 17));
      expect(harness.audio.open, isFalse);
      expect(container.read(callProvider)?.isLive ?? false, isFalse);
    });
  });

  test('a phone with a wrong clock shows the right time', () {
    harness.run((time, container, calls) {
      harness.api.current = voiceCall(
        status: CallStatus.connected,
        serverTime: callNow.add(const Duration(hours: 3)),
        connectedAt: callNow.add(const Duration(hours: 3)).subtract(const Duration(seconds: 12)),
      );
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      expect(container.read(callProvider)?.connectedAt, callNow.subtract(const Duration(seconds: 12)));
    });
  });

  test('muting works from the app and from the phone without going in circles', () {
    harness.run((time, container, calls) {
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      calls.setMuted(true);
      harness.phone.emit(CallPhoneEventType.muted, 'call-1');
      time.flushMicrotasks();
      expect(harness.audio.muted, isTrue);
      expect(harness.phone.actions.where((action) => action.startsWith('muted')), ['muted:call-1:true']);
      harness.phone.emit(CallPhoneEventType.unmuted, 'call-1');
      time.flushMicrotasks();
      expect(container.read(callProvider)?.muted, isFalse);
      calls.setSpeaker(true);
      expect(harness.audio.speaker, isTrue);
    });
  });

  test('an app that starts again takes up the running call', () {
    harness.api.live = at(Duration.zero, CallStatus.connected);
    harness.api.current = harness.api.live!;
    harness.run((time, container, calls) {
      calls.restore();
      time.flushMicrotasks();
      expect(container.read(callProvider)?.stage, CallStage.connected);
      expect(harness.audio.joined, hasLength(1));
    });
  });

  test('an answer given before the app was ready is not lost', () {
    harness.api.live = voiceCall(outgoing: false);
    harness.api.current = harness.api.live!;
    harness.phone.answered = 'call-1';
    harness.run((time, container, calls) {
      calls.restore();
      time.flushMicrotasks();
      expect(harness.api.requests, contains('accept:call-1'));
      expect(harness.audio.joined, ['from-accept']);
      expect(harness.phone.actions, isNot(contains(startsWith('incoming'))));
    });
  });

  test('a call screen left over from before is closed', () {
    harness.phone.answered = 'call-0';
    harness.run((time, container, calls) {
      calls.restore();
      time.flushMicrotasks();
      expect(harness.phone.actions, ['end-all']);
    });
  });

  test('leaving the account ends the audio and every call screen', () {
    harness.run((time, container, calls) {
      harness.api.current = at(Duration.zero, CallStatus.connected);
      calls.start(conversationId: 'c-1', name: 'Moussa');
      time.flushMicrotasks();
      expect(harness.audio.open, isTrue);
      container.dispose();
      expect(harness.audio.open, isFalse);
      expect(harness.phone.actions.last, 'end-all');
    });
  });
}
