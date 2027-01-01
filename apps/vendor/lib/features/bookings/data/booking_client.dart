class BookingClient {
  const BookingClient({this.name, this.avatarUrl, this.earlierVisits = 0});

  factory BookingClient.fromJson(Map<String, dynamic> json) => BookingClient(
    name: json['name'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    earlierVisits: (json['earlierVisits'] as num?)?.toInt() ?? 0,
  );

  final String? name;
  final String? avatarUrl;
  final int earlierVisits;
}
