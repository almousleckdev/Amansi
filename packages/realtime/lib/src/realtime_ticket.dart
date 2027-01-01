class RealtimeTicket {
  const RealtimeTicket({required this.ticket, required this.expiresInSeconds, required this.endpoint, this.partyTopic});

  factory RealtimeTicket.fromJson(Map<String, dynamic> json) => RealtimeTicket(
    ticket: json['ticket'] as String,
    expiresInSeconds: (json['expiresInSeconds'] as num).toInt(),
    endpoint: json['endpoint'] as String,
    partyTopic: json['partyTopic'] as String?,
  );

  final String ticket;
  final int expiresInSeconds;
  final String endpoint;
  final String? partyTopic;
}
