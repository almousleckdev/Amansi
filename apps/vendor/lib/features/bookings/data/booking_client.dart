class BookingClient {
  const BookingClient({this.name, this.avatarUrl});

  factory BookingClient.fromJson(Map<String, dynamic> json) =>
      BookingClient(name: json['name'] as String?, avatarUrl: json['avatarUrl'] as String?);

  final String? name;
  final String? avatarUrl;
}
