import '../../remembered/data/remembered_restaurant_dto.dart';

class FootprintEntryDto extends RememberedRestaurantDto {
  const FootprintEntryDto({
    required super.businessId,
    required super.displayName,
    required super.available,
    required super.canOrder,
    required super.ratingCount,
    required this.lastViewedAt,
    super.locationId,
    super.logoUrl,
    super.coverImageUrl,
    super.address,
    super.availability,
    super.distanceMeters,
    super.ratingAverage,
  });

  FootprintEntryDto.fromJson(super.json)
    : lastViewedAt = DateTime.parse(json['lastViewedAt'] as String),
      super.fromJson();

  final DateTime lastViewedAt;
}
