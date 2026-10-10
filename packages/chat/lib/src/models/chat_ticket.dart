class ChatTicket {
  const ChatTicket({
    required this.ticket,
    required this.expiresInSeconds,
    required this.endpoint,
    required this.partyTopic,
  });

  factory ChatTicket.fromJson(Map<String, dynamic> json) => ChatTicket(
    ticket: json['ticket'] as String,
    expiresInSeconds: (json['expiresInSeconds'] as num).toInt(),
    endpoint: json['endpoint'] as String,
    partyTopic: json['partyTopic'] as String,
  );

  final String ticket;
  final int expiresInSeconds;
  final String endpoint;
  final String partyTopic;
}
