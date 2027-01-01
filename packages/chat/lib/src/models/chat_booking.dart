class ChatBooking {
  const ChatBooking({required this.id, required this.startsAt, required this.partySize, this.tables = const []});

  factory ChatBooking.fromJson(Map<String, dynamic> json) => ChatBooking(
    id: json['id'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    partySize: (json['partySize'] as num).toInt(),
    tables: [for (final number in json['tables'] as List<dynamic>? ?? const []) (number as num).toInt()],
  );

  final String id;
  final DateTime startsAt;
  final int partySize;
  final List<int> tables;
}
