import 'active_promotion_dto.dart';
import '../../../core/json/json_list_reader.dart';
import 'coupon_offer_dto.dart';
import 'dish_promotion_dto.dart';

class LocationOffersDto {
  const LocationOffersDto({
    required this.locationId,
    required this.promotions,
    required this.coupons,
    this.dishPromotions = const [],
  });

  factory LocationOffersDto.fromJson(Map<String, dynamic> json) => LocationOffersDto(
    locationId: json['locationId'] as String,
    promotions: (json['promotions'] as List)
        .map((item) => ActivePromotionDto.fromJson(item as Map<String, dynamic>))
        .toList(),
    coupons: (json['coupons'] as List).map((item) => CouponOfferDto.fromJson(item as Map<String, dynamic>)).toList(),
    dishPromotions: json['dishPromotions'] == null
        ? const []
        : readObjectList(json['dishPromotions'], DishPromotionDto.fromJson),
  );

  static const none = LocationOffersDto(locationId: '', promotions: [], coupons: []);

  final String locationId;
  final List<ActivePromotionDto> promotions;
  final List<CouponOfferDto> coupons;
  final List<DishPromotionDto> dishPromotions;

  bool get isEmpty => promotions.isEmpty && coupons.isEmpty && dishPromotions.isEmpty;

  bool get hasFreeDelivery =>
      promotions.any((promotion) => promotion.isFreeDelivery) || coupons.any((coupon) => coupon.isFreeDelivery);
}
