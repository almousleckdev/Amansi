class RestaurantCustomer {
  const RestaurantCustomer({
    required this.id,
    required this.visits,
    required this.lastVisitAt,
    this.firstName,
    this.avatarUrl,
    this.giftReady = false,
  });

  factory RestaurantCustomer.fromJson(Map<String, dynamic> json) => RestaurantCustomer(
    id: json['id'] as String,
    firstName: json['firstName'] as String?,
    avatarUrl: json['avatarUrl'] as String?,
    visits: (json['visits'] as num).toInt(),
    lastVisitAt: DateTime.parse(json['lastVisitAt'] as String),
    giftReady: json['giftReady'] as bool,
  );

  final String id;
  final String? firstName;
  final String? avatarUrl;
  final int visits;
  final DateTime lastVisitAt;
  final bool giftReady;
}
