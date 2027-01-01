import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:user_app/features/promotions/data/active_promotion_dto.dart';
import 'package:user_app/features/promotions/data/campaign_dto.dart';
import 'package:user_app/features/promotions/data/coupon_offer_dto.dart';
import 'package:user_app/features/promotions/data/coupon_gift_reason.dart';
import 'package:user_app/features/promotions/data/customer_coupon_dto.dart';
import 'package:user_app/features/promotions/data/dish_price_promotion_dto.dart';
import 'package:user_app/features/promotions/data/dish_promotion_dto.dart';
import 'package:user_app/features/promotions/data/location_offers_dto.dart';
import 'package:user_app/features/promotions/data/nearby_promotions_dto.dart';
import 'package:user_app/features/promotions/data/new_restaurant_dto.dart';
import 'package:user_app/features/promotions/data/personal_coupon_state.dart';
import 'package:user_app/features/promotions/data/promoted_dish_dto.dart';
import 'package:user_app/features/promotions/data/promoted_restaurant_dto.dart';
import 'package:user_app/features/promotions/data/promotions_repository.dart';

ActivePromotionDto buildPromotion({
  String id = 'p-1',
  String name = 'Offer',
  String target = 'FOOD',
  DiscountKind kind = DiscountKind.percentage,
  int value = 1000,
  int? minimumOrder,
  bool newCustomersOnly = false,
}) => ActivePromotionDto(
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
}) => CouponOfferDto(
  code: code,
  target: target,
  kind: kind,
  value: value,
  minimumOrder: minimumOrder,
  restaurantOnly: restaurantOnly,
  description: description,
  validUntil: DateTime.utc(2026, 12, 31),
);

DishPricePromotionDto buildDishPrice({
  int price = 5200,
  int value = 2000,
  DiscountKind kind = DiscountKind.percentage,
}) => DishPricePromotionDto(
  price: MoneyDto(amountMinorUnits: price, currency: 'XOF'),
  kind: kind,
  value: value,
  until: DateTime.utc(2027, 1, 16),
);

DishPromotionDto buildSetMenu({int price = 2500, List<String> itemIds = const ['p-1', 'p-2'], bool runsNow = true}) =>
    DishPromotionDto(
      id: 'menu',
      name: 'Midi complet',
      kind: DiscountKind.setPrice,
      value: price,
      newCustomersOnly: false,
      validUntil: DateTime.utc(2027, 1, 16),
      runsNow: runsNow,
      itemIds: itemIds,
    );

PromotedDishDto buildPromotedDish({
  String id = 'dish-1',
  String name = 'Capitaine braisé',
  int price = 6500,
  int promotedPrice = 5200,
  String restaurant = 'Chez Awa',
}) => PromotedDishDto(
  id: id,
  name: name,
  price: MoneyDto(amountMinorUnits: price, currency: 'XOF'),
  promotion: buildDishPrice(price: promotedPrice),
  restaurant: PromotedRestaurantDto(locationId: 'loc-1', name: restaurant),
);

CustomerCouponDto buildCustomerCoupon({
  String code = 'NAGIFT2345',
  String kind = 'FIXED',
  int value = 1000,
  int? minimumOrder = 5000,
  int? maxDiscount,
  PersonalCouponState state = PersonalCouponState.available,
  CouponGiftReason? giftReason = CouponGiftReason.welcome,
  String? campaignTitle,
  DateTime? validUntil,
}) => CustomerCouponDto(
  id: 'id-$code',
  code: code,
  kind: kind,
  value: value,
  minimumOrder: minimumOrder,
  maxDiscount: maxDiscount,
  state: state,
  giftReason: giftReason,
  campaignTitle: campaignTitle,
  validUntil: validUntil ?? DateTime.utc(2027, 1, 7, 12),
);

class FakePromotionsRepository implements PromotionsRepository {
  Map<String, LocationOffersDto> offers = {};
  NearbyPromotionsDto promotions = NearbyPromotionsDto.none;
  List<NewRestaurantDto> restaurants = const [];
  List<CampaignDto> running = const [];
  List<CustomerCouponDto> held = const [];
  CustomerCouponDto? gift;
  Exception? couponError;
  int giftRequests = 0;

  @override
  Future<List<CustomerCouponDto>> myCoupons() async => couponError == null ? held : throw couponError!;

  @override
  Future<CustomerCouponDto?> giftOfTheDay() async {
    giftRequests++;
    if (couponError != null) throw couponError!;
    return gift;
  }

  @override
  Future<NearbyPromotionsDto> nearby({required double latitude, required double longitude}) async => promotions;

  @override
  Future<List<NewRestaurantDto>> newRestaurants({required double latitude, required double longitude}) async =>
      restaurants;

  @override
  Future<List<CampaignDto>> campaigns({required double latitude, required double longitude}) async => running;

  @override
  Future<Map<String, LocationOffersDto>> offersAt(List<String> locationIds) async => {
    for (final id in locationIds)
      if (offers.containsKey(id)) id: offers[id]!,
  };
}
