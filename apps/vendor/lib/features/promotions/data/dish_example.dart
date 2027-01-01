class DishExample {
  const DishExample({
    required this.dishName,
    required this.price,
    required this.discount,
    required this.customerPays,
    required this.restaurantReceives,
  });

  factory DishExample.fromJson(Map<String, dynamic> json) => DishExample(
    dishName: json['dishName'] as String,
    price: (json['price'] as num).toInt(),
    discount: (json['discount'] as num).toInt(),
    customerPays: (json['customerPays'] as num).toInt(),
    restaurantReceives: (json['restaurantReceives'] as num).toInt(),
  );

  final String dishName;
  final int price;
  final int discount;
  final int customerPays;
  final int restaurantReceives;
}
