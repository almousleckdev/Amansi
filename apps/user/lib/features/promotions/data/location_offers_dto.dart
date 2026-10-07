import 'active_promotion_dto.dart';
import 'coupon_offer_dto.dart';

class LocationOffersDto {
  const LocationOffersDto({required this.locationId, required this.promotions, required this.coupons});

  factory LocationOffersDto.fromJson(Map<String, dynamic> json) => LocationOffersDto(
        locationId: json['locationId'] as String,
        promotions: (json['promotions'] as List)
            .map((item) => ActivePromotionDto.fromJson(item as Map<String, dynamic>))
            .toList(),
        coupons: (json['coupons'] as List).map((item) => CouponOfferDto.fromJson(item as Map<String, dynamic>)).toList(),
      );

  static const none = LocationOffersDto(locationId: '', promotions: [], coupons: []);

  final String locationId;
  final List<ActivePromotionDto> promotions;
  final List<CouponOfferDto> coupons;

  bool get isEmpty => promotions.isEmpty && coupons.isEmpty;

  bool get hasFreeDelivery =>
      promotions.any((promotion) => promotion.isFreeDelivery) || coupons.any((coupon) => coupon.isFreeDelivery);
}
