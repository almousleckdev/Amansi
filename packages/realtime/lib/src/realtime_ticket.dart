class RealtimeTicket {
  const RealtimeTicket({required this.ticket, required this.expiresInSeconds, required this.endpoint});

  factory RealtimeTicket.fromJson(Map<String, dynamic> json) => RealtimeTicket(
    ticket: json['ticket'] as String,
    expiresInSeconds: (json['expiresInSeconds'] as num).toInt(),
    endpoint: json['endpoint'] as String,
  );

  final String ticket;
  final int expiresInSeconds;
  final String endpoint;
}
