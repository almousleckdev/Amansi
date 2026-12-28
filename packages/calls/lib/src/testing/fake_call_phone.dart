import 'dart:async';

import '../phone/call_phone.dart';
import '../phone/call_phone_event.dart';
import '../phone/call_phone_event_type.dart';

class FakeCallPhone implements CallPhone {
  final _events = StreamController<CallPhoneEvent>.broadcast(sync: true);
  final List<String> actions = [];
  String? answered;

  @override
  bool answersInApp = true;

  void emit(CallPhoneEventType type, String callId) => _events.add(CallPhoneEvent(type, callId));

  @override
  Stream<CallPhoneEvent> get events => _events.stream;

  @override
  Future<String?> answeredCall() async => answered;

  @override
  Future<void> showIncoming(String callId, {String? name, required Duration ringFor}) async =>
      actions.add('incoming:$callId:$name:${ringFor.inSeconds}');

  @override
  Future<void> showOutgoing(String callId, {required String name}) async => actions.add('outgoing:$callId:$name');

  @override
  Future<void> showAnswered(String callId, {required String name}) async => actions.add('answered:$callId');

  @override
  Future<void> showConnected(String callId) async => actions.add('connected:$callId');

  @override
  Future<void> setMuted(String callId, bool muted) async => actions.add('muted:$callId:$muted');

  @override
  Future<void> end(String callId) async => actions.add('end:$callId');

  @override
  Future<void> endAll() async => actions.add('end-all');
}
