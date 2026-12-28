import 'call_end_reason.dart';
import 'call_join_key.dart';
import 'call_status.dart';

class VoiceCall {
  const VoiceCall({
    required this.id,
    required this.outgoing,
    required this.status,
    required this.counterpartName,
    required this.serverTime,
    this.counterpartAvatarUrl,
    this.counterpartPhone,
    this.endReason,
    this.connectedAt,
    this.deadlineAt,
    this.reconnecting = false,
    this.joinKey,
  });

  factory VoiceCall.fromJson(Map<String, dynamic> json) {
    final reason = json['endReason'] as String?;
    final key = json['joinKey'] as Map<String, dynamic>?;
    return VoiceCall(
      id: json['id'] as String,
      outgoing: json['direction'] == 'OUTGOING',
      status: CallStatus.parse(json['status'] as String?),
      endReason: reason == null ? null : CallEndReason.parse(reason),
      counterpartName: json['counterpartName'] as String? ?? '',
      counterpartAvatarUrl: json['counterpartAvatarUrl'] as String?,
      counterpartPhone: json['counterpartPhone'] as String?,
      connectedAt: _moment(json['connectedAt']),
      deadlineAt: _moment(json['deadlineAt']),
      serverTime: DateTime.parse(json['serverTime'] as String),
      reconnecting: json['reconnecting'] as bool? ?? false,
      joinKey: key == null ? null : CallJoinKey.fromJson(key),
    );
  }

  static DateTime? _moment(Object? value) => value == null ? null : DateTime.parse(value as String);

  final String id;
  final bool outgoing;
  final CallStatus status;
  final CallEndReason? endReason;
  final String counterpartName;
  final String? counterpartAvatarUrl;
  final String? counterpartPhone;
  final DateTime? connectedAt;
  final DateTime? deadlineAt;
  final DateTime serverTime;
  final bool reconnecting;
  final CallJoinKey? joinKey;
}
