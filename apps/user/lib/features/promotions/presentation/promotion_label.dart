import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:intl/intl.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/active_promotion_dto.dart';
import '../data/coupon_offer_dto.dart';
import '../data/dish_promotion_dto.dart';
import '../data/location_offers_dto.dart';

String _amount(int value, String localeName) => MoneyDto(amountMinorUnits: value, currency: 'XOF').format(localeName);

String describePromotion(AppLocalizations l10n, ActivePromotionDto promotion, String localeName) {
  if (promotion.isFreeDelivery) return l10n.promotionFreeDelivery;
  return switch ((promotion.target, promotion.isPercentage)) {
    ('FOOD', true) => l10n.promotionPercentOffOrder(percentLabel(promotion.value, localeName)),
    ('FOOD', false) => l10n.promotionAmountOffOrder(_amount(promotion.value, localeName)),
    ('DELIVERY_FEE', true) => l10n.promotionPercentOffDelivery(percentLabel(promotion.value, localeName)),
    ('DELIVERY_FEE', false) => l10n.promotionAmountOffDelivery(_amount(promotion.value, localeName)),
    (_, true) => l10n.promotionPercentOffServiceFee(percentLabel(promotion.value, localeName)),
    (_, false) => l10n.promotionAmountOffServiceFee(_amount(promotion.value, localeName)),
  };
}

String describeCoupon(AppLocalizations l10n, CouponOfferDto coupon, String localeName) {
  if (coupon.isFreeDelivery) return l10n.promotionFreeDelivery;
  return switch ((coupon.target, coupon.isPercentage)) {
    ('FOOD', true) => l10n.promotionPercentOffOrder(percentLabel(coupon.value, localeName)),
    ('FOOD', false) => l10n.promotionAmountOffOrder(_amount(coupon.value, localeName)),
    ('DELIVERY_FEE', true) => l10n.promotionPercentOffDelivery(percentLabel(coupon.value, localeName)),
    ('DELIVERY_FEE', false) => l10n.promotionAmountOffDelivery(_amount(coupon.value, localeName)),
    (_, true) => l10n.promotionPercentOffServiceFee(percentLabel(coupon.value, localeName)),
    (_, false) => l10n.promotionAmountOffServiceFee(_amount(coupon.value, localeName)),
  };
}

String describeMinimumOrder(AppLocalizations l10n, int amount, String localeName) =>
    l10n.promotionMinimumOrder(_amount(amount, localeName));

String? describePromotionCondition(AppLocalizations l10n, ActivePromotionDto promotion, String localeName) {
  final parts = <String>[
    if (promotion.minimumOrder != null) describeMinimumOrder(l10n, promotion.minimumOrder!, localeName),
    if (promotion.newCustomersOnly) l10n.promotionNewCustomers,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

String? describeCouponCondition(AppLocalizations l10n, CouponOfferDto coupon, String localeName) =>
    coupon.minimumOrder == null ? null : describeMinimumOrder(l10n, coupon.minimumOrder!, localeName);

String discountLabel(
  AppLocalizations l10n, {
  required DiscountKind kind,
  required int value,
  required String localeName,
}) => switch (kind) {
  DiscountKind.percentage => l10n.offerChipPercentOff(percentLabel(value, localeName)),
  DiscountKind.fixed => l10n.offerChipAmountOff(_amount(value, localeName)),
  DiscountKind.oneFree => l10n.offerChipOneFree,
  DiscountKind.setPrice => l10n.offerChipSetMenu(_amount(value, localeName)),
};

String dishPromotionLabel(AppLocalizations l10n, DishPromotionDto promotion, String localeName) {
  final label = discountLabel(l10n, kind: promotion.kind, value: promotion.value, localeName: localeName);
  return promotion.kind == DiscountKind.setPrice ? label : l10n.promotionOnSomeDishes(label);
}

String shortPromotionLabel(AppLocalizations l10n, ActivePromotionDto promotion, String localeName) {
  if (promotion.isFreeDelivery) return l10n.promotionFreeDelivery;
  final amount = discountLabel(l10n, kind: promotion.kind, value: promotion.value, localeName: localeName);
  return promotion.target == 'FOOD'
      ? l10n.promotionOnWholeMenu(amount)
      : describePromotion(l10n, promotion, localeName);
}

String lastDayLabel(DateTime until, String localeName) =>
    DateFormat.MMMMd(localeName).format(operatingTime(until.subtract(const Duration(seconds: 1))));

String describeDishPromotion(AppLocalizations l10n, DishPromotionDto promotion, String localeName) => [
  dishPromotionLabel(l10n, promotion, localeName),
  ...dishPromotionConditions(l10n, promotion, localeName),
].join(', ');

List<String> dishPromotionConditions(AppLocalizations l10n, DishPromotionDto promotion, String localeName) {
  final from = promotion.activeFrom;
  final until = promotion.activeUntil;
  return [
    if (promotion.activeDays.isNotEmpty && promotion.activeDays.length < DateTime.daysPerWeek)
      promotion.activeDays.map((day) => DateFormat.E(localeName).format(DateTime(2024, 1, day))).join(' '),
    if (from != null && until != null) l10n.promotionHours(from, until),
    if (promotion.minimumOrder case final minimum?) describeMinimumOrder(l10n, minimum, localeName),
    if (promotion.newCustomersOnly) l10n.promotionNewCustomers,
    l10n.offerEnds(lastDayLabel(promotion.validUntil, localeName)),
  ];
}

String? bestOfferLine(AppLocalizations l10n, LocationOffersDto offers, String localeName) {
  final promotion = offers.promotions.firstOrNull;
  if (promotion != null) {
    return [
      shortPromotionLabel(l10n, promotion, localeName),
      if (promotion.validUntil case final until?) l10n.offerEnds(lastDayLabel(until, localeName)),
    ].join(', ');
  }
  final onDishes = offers.dishPromotions.firstOrNull;
  return onDishes == null ? null : describeDishPromotion(l10n, onDishes, localeName);
}

List<String> offerChips(AppLocalizations l10n, LocationOffersDto offers, String localeName, {int max = 3}) {
  final chips = <String>[];
  if (offers.hasFreeDelivery) chips.add(l10n.promotionFreeDelivery);
  for (final promotion in offers.promotions) {
    if (promotion.isFreeDelivery) continue;
    chips.add(discountLabel(l10n, kind: promotion.kind, value: promotion.value, localeName: localeName));
  }
  for (final promotion in offers.dishPromotions.where((promotion) => promotion.runsNow)) {
    chips.add(dishPromotionLabel(l10n, promotion, localeName));
  }
  for (final coupon in offers.coupons) {
    if (coupon.isFreeDelivery) continue;
    chips.add(l10n.offerChipCode(coupon.code));
  }
  return chips.take(max).toList();
}
