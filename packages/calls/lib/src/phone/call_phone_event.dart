import 'call_phone_event_type.dart';

class CallPhoneEvent {
  const CallPhoneEvent(this.type, this.callId);

  final CallPhoneEventType type;
  final String callId;
}
