import 'apple_call_bridge.dart';
import 'call_phone.dart';
import 'call_phone_event.dart';

class IphoneCallPhone implements CallPhone {
  IphoneCallPhone(this._bridge);

  final AppleCallBridge _bridge;

  @override
  bool get answersInApp => false;

  @override
  Stream<CallPhoneEvent> get events => _bridge.events;

  @override
  Future<String?> answeredCall() async {
    await _bridge.ready();
    return null;
  }

  @override
  Future<void> showIncoming(String callId, {String? name, required Duration ringFor}) =>
      _bridge.showIncoming(callId, name: name);

  @override
  Future<void> showOutgoing(String callId, {required String name}) => _bridge.showOutgoing(callId, name: name);

  @override
  Future<void> showAnswered(String callId, {required String name}) async {}

  @override
  Future<void> showConnected(String callId) => _bridge.showConnected(callId);

  @override
  Future<void> setMuted(String callId, bool muted) => _bridge.setMuted(callId, muted);

  @override
  Future<void> end(String callId) => _bridge.end(callId);

  @override
  Future<void> endAll() => _bridge.endAll();
}
