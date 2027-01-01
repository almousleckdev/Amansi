class OrderCustomer {
  const OrderCustomer({required this.name, this.avatarUrl});

  factory OrderCustomer.fromJson(Map<String, dynamic> json) =>
      OrderCustomer(name: json['name'] as String, avatarUrl: json['avatarUrl'] as String?);

  static OrderCustomer? maybeFromJson(Object? json) =>
      json == null ? null : OrderCustomer.fromJson(json as Map<String, dynamic>);

  final String name;
  final String? avatarUrl;
}
