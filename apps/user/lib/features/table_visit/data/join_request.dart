import 'join_request_status.dart';

class JoinRequest {
  const JoinRequest({required this.id, required this.status});

  factory JoinRequest.fromJson(Map<String, dynamic> json) =>
      JoinRequest(id: json['id'] as String, status: JoinRequestStatus.parse(json['status'] as String));

  final String id;
  final JoinRequestStatus status;
}
