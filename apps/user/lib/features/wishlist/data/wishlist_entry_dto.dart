import '../../remembered/data/remembered_restaurant_dto.dart';

class WishlistEntryDto extends RememberedRestaurantDto {
  const WishlistEntryDto({
    required super.businessId,
    required super.displayName,
    required super.available,
    required super.canOrder,
    required super.ratingCount,
    required this.addedAt,
    super.locationId,
    super.logoUrl,
    super.coverImageUrl,
    super.address,
    super.availability,
    super.distanceMeters,
    super.ratingAverage,
  });

  WishlistEntryDto.fromJson(super.json) : addedAt = DateTime.parse(json['addedAt'] as String), super.fromJson();

  final DateTime addedAt;
}
