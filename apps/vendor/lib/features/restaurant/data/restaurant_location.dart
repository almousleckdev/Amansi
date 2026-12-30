class RestaurantLocation {
  const RestaurantLocation({required this.id, required this.name, required this.online});

  factory RestaurantLocation.fromJson(Map<String, dynamic> json) =>
      RestaurantLocation(id: json['id'] as String, name: json['name'] as String, online: json['status'] == 'OPEN');

  final String id;
  final String name;
  final bool online;
}
