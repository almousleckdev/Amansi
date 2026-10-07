import 'package:user_app/features/promotions/data/active_promotion_dto.dart';
import 'package:user_app/features/promotions/data/coupon_offer_dto.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/features/promotions/data/promotions_repository.dart';

ActivePromotionDto buildPromotion({
  String id = 'p-1',
  String name = 'Offer',
  String target = 'FOOD',
  String kind = 'PERCENTAGE',
  int value = 1000,
  int? minimumOrder,
  bool newCustomersOnly = false,
}) =>
    ActivePromotionDto(
      id: id,
      name: name,
      target: target,
      kind: kind,
      value: value,
      minimumOrder: minimumOrder,
      newCustomersOnly: newCustomersOnly,
    );

CouponOfferDto buildCouponOffer({
  String code = 'AWA10',
  String target = 'FOOD',
  String kind = 'PERCENTAGE',
  int value = 1000,
  int? minimumOrder,
  bool restaurantOnly = true,
  String? description,
}) =>
    CouponOfferDto(
      code: code,
      target: target,
      kind: kind,
      value: value,
      minimumOrder: minimumOrder,
      restaurantOnly: restaurantOnly,
      description: description,
      validUntil: DateTime.utc(2026, 12, 31),
    );

class FakePromotionsRepository implements PromotionsRepository {
  Map<String, LocationOffersDto> offers = {};

  @override
  Future<Map<String, LocationOffersDto>> offersAt(List<String> locationIds) async => {
        for (final id in locationIds)
          if (offers.containsKey(id)) id: offers[id]!,
      };
}
