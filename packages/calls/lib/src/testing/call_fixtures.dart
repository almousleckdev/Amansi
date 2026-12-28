import '../models/call_end_reason.dart';
import '../models/call_join_key.dart';
import '../models/call_status.dart';
import '../models/voice_call.dart';

final DateTime callNow = DateTime.utc(2026, 12, 28, 12);

VoiceCall voiceCall({
  String id = 'call-1',
  bool outgoing = true,
  CallStatus status = CallStatus.ringing,
  CallEndReason? endReason,
  String name = 'Moussa',
  String? phone,
  DateTime? serverTime,
  DateTime? connectedAt,
  Duration left = const Duration(seconds: 45),
  bool reconnecting = false,
  CallJoinKey? joinKey,
}) {
  final now = serverTime ?? callNow;
  return VoiceCall(
    id: id,
    outgoing: outgoing,
    status: status,
    endReason: endReason ?? (status == CallStatus.ended ? CallEndReason.hungUp : null),
    counterpartName: name,
    counterpartPhone: phone,
    serverTime: now,
    connectedAt: connectedAt ?? (status == CallStatus.connected ? now : null),
    deadlineAt: status == CallStatus.ended ? null : now.add(left),
    reconnecting: reconnecting,
    joinKey: joinKey,
  );
}
