class OrderCustomer {
  const OrderCustomer({required this.name, this.avatarUrl});

  factory OrderCustomer.fromJson(Map<String, dynamic> json) =>
      OrderCustomer(name: json['name'] as String, avatarUrl: json['avatarUrl'] as String?);

  final String name;
  final String? avatarUrl;
}
