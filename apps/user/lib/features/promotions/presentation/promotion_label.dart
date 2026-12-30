import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/active_promotion_dto.dart';
import '../data/coupon_offer_dto.dart';
import '../data/location_offers_dto.dart';

String _percent(int basisPoints) {
  final percent = basisPoints / 100;
  return percent == percent.roundToDouble() ? percent.round().toString() : percent.toStringAsFixed(1);
}

String _amount(int value, String localeName) => MoneyDto(amountMinorUnits: value, currency: 'XOF').format(localeName);

String describePromotion(AppLocalizations l10n, ActivePromotionDto promotion, String localeName) {
  if (promotion.isFreeDelivery) return l10n.promotionFreeDelivery;
  return switch ((promotion.target, promotion.isPercentage)) {
    ('FOOD', true) => l10n.promotionPercentOffOrder(_percent(promotion.value)),
    ('FOOD', false) => l10n.promotionAmountOffOrder(_amount(promotion.value, localeName)),
    ('DELIVERY_FEE', true) => l10n.promotionPercentOffDelivery(_percent(promotion.value)),
    ('DELIVERY_FEE', false) => l10n.promotionAmountOffDelivery(_amount(promotion.value, localeName)),
    (_, true) => l10n.promotionPercentOffServiceFee(_percent(promotion.value)),
    (_, false) => l10n.promotionAmountOffServiceFee(_amount(promotion.value, localeName)),
  };
}

String describeCoupon(AppLocalizations l10n, CouponOfferDto coupon, String localeName) {
  if (coupon.isFreeDelivery) return l10n.promotionFreeDelivery;
  return switch ((coupon.target, coupon.isPercentage)) {
    ('FOOD', true) => l10n.promotionPercentOffOrder(_percent(coupon.value)),
    ('FOOD', false) => l10n.promotionAmountOffOrder(_amount(coupon.value, localeName)),
    ('DELIVERY_FEE', true) => l10n.promotionPercentOffDelivery(_percent(coupon.value)),
    ('DELIVERY_FEE', false) => l10n.promotionAmountOffDelivery(_amount(coupon.value, localeName)),
    (_, true) => l10n.promotionPercentOffServiceFee(_percent(coupon.value)),
    (_, false) => l10n.promotionAmountOffServiceFee(_amount(coupon.value, localeName)),
  };
}

String? describePromotionCondition(AppLocalizations l10n, ActivePromotionDto promotion, String localeName) {
  final parts = <String>[
    if (promotion.minimumOrder != null) l10n.promotionMinimumOrder(_amount(promotion.minimumOrder!, localeName)),
    if (promotion.newCustomersOnly) l10n.promotionNewCustomers,
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

String? describeCouponCondition(AppLocalizations l10n, CouponOfferDto coupon, String localeName) =>
    coupon.minimumOrder == null ? null : l10n.promotionMinimumOrder(_amount(coupon.minimumOrder!, localeName));

String shortOfferLabel(AppLocalizations l10n, bool freeDelivery, bool percentage, int value, String localeName) {
  if (freeDelivery) return l10n.offerShortFree;
  return percentage ? l10n.offerChipPercentOff(_percent(value)) : l10n.offerChipAmountOff(_amount(value, localeName));
}

String _shortPercent(AppLocalizations l10n, int basisPoints) => l10n.offerChipPercentOff(_percent(basisPoints));

List<String> offerChips(AppLocalizations l10n, LocationOffersDto offers, String localeName, {int max = 3}) {
  final chips = <String>[];
  if (offers.hasFreeDelivery) chips.add(l10n.promotionFreeDelivery);
  for (final promotion in offers.promotions) {
    if (promotion.isFreeDelivery) continue;
    chips.add(
      promotion.isPercentage
          ? _shortPercent(l10n, promotion.value)
          : l10n.offerChipAmountOff(_amount(promotion.value, localeName)),
    );
  }
  for (final coupon in offers.coupons) {
    if (coupon.isFreeDelivery) continue;
    chips.add(l10n.offerChipCode(coupon.code));
  }
  return chips.take(max).toList();
}
