import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'dish_price_promotion_dto.dart';
import 'promoted_restaurant_dto.dart';

class PromotedDishDto {
  const PromotedDishDto({
    required this.id,
    required this.name,
    required this.price,
    required this.promotion,
    required this.restaurant,
    this.imageUrl,
  });

  factory PromotedDishDto.fromJson(Map<String, dynamic> json) => PromotedDishDto(
    id: json['id'] as String,
    name: json['name'] as String,
    imageUrl: json['imageUrl'] as String?,
    price: MoneyDto.fromJson(json['price'] as Map<String, dynamic>),
    promotion: DishPricePromotionDto.fromJson(json['promotion'] as Map<String, dynamic>),
    restaurant: PromotedRestaurantDto.fromJson(json['restaurant'] as Map<String, dynamic>),
  );

  final String id;
  final String name;
  final String? imageUrl;
  final MoneyDto price;
  final DishPricePromotionDto promotion;
  final PromotedRestaurantDto restaurant;

  MoneyDto? get formerPrice => promotion.lowersPrice ? price : null;
}
