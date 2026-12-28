import 'call_phone_event.dart';

abstract interface class CallPhone {
  Stream<CallPhoneEvent> get events;

  bool get answersInApp;

  Future<String?> answeredCall();

  Future<void> showIncoming(String callId, {String? name, required Duration ringFor});

  Future<void> showOutgoing(String callId, {required String name});

  Future<void> showAnswered(String callId, {required String name});

  Future<void> showConnected(String callId);

  Future<void> setMuted(String callId, bool muted);

  Future<void> end(String callId);

  Future<void> endAll();
}
