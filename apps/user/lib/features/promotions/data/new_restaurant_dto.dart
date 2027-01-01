import '../../home/data/storefront_location_dto.dart';
import 'new_restaurant_reason.dart';

class NewRestaurantDto {
  const NewRestaurantDto({required this.location, required this.reason, this.category});

  factory NewRestaurantDto.fromJson(Map<String, dynamic> json) => NewRestaurantDto(
    location: StorefrontLocationDto.fromJson(json['location'] as Map<String, dynamic>),
    category: json['category'] as String?,
    reason: NewRestaurantReason.fromName(json['reason'] as String),
  );

  final StorefrontLocationDto location;
  final String? category;
  final NewRestaurantReason reason;
}
