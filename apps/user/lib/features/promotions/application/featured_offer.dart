import '../../../l10n/generated/app_localizations.dart';
import '../../home/data/storefront_location_dto.dart';
import '../data/coupon_offer_dto.dart';
import '../data/location_offers_dto.dart';
import '../presentation/promotion_label.dart';

class FeaturedOffer {
  const FeaturedOffer({
    required this.location,
    required this.label,
    required this.shortLabel,
    required this.score,
    this.code,
    this.condition,
    this.until,
  });

  final StorefrontLocationDto location;
  final String label;
  final String shortLabel;
  final int score;
  final String? code;
  final String? condition;
  final DateTime? until;
}

List<FeaturedOffer> featuredOffers(
  AppLocalizations l10n,
  List<StorefrontLocationDto> locations,
  Map<String, LocationOffersDto> offers,
  String localeName, {
  int limit = 3,
}) {
  final candidates = <FeaturedOffer>[];
  for (final location in locations) {
    final found = offers[location.id];
    if (found == null || found.isEmpty || location.availability != 'OPEN') {
      continue;
    }
    for (final promotion in found.promotions) {
      candidates.add(
        FeaturedOffer(
          location: location,
          label: describePromotion(l10n, promotion, localeName),
          shortLabel: shortOfferLabel(
            l10n,
            promotion.isFreeDelivery,
            promotion.isPercentage,
            promotion.value,
            localeName,
          ),
          score: _score(
            promotion.isFreeDelivery,
            promotion.isPercentage,
            promotion.value,
          ),
          condition: describePromotionCondition(l10n, promotion, localeName),
          until: promotion.validUntil,
        ),
      );
    }
    for (final coupon in found.coupons) {
      candidates.add(
        FeaturedOffer(
          location: location,
          label: describeCoupon(l10n, coupon, localeName),
          shortLabel: shortOfferLabel(
            l10n,
            coupon.isFreeDelivery,
            coupon.isPercentage,
            coupon.value,
            localeName,
          ),
          score: _score(
            coupon.isFreeDelivery,
            coupon.isPercentage,
            coupon.value,
          ),
          code: coupon.code,
          condition: describeCouponCondition(l10n, coupon, localeName),
          until: coupon.validUntil,
        ),
      );
    }
  }
  candidates.sort((a, b) => b.score.compareTo(a.score));
  final picked = <FeaturedOffer>[];
  for (final candidate in candidates) {
    if (picked.length == limit) break;
    if (picked.every((offer) => offer.location.id != candidate.location.id)) {
      picked.add(candidate);
    }
  }
  for (final candidate in candidates) {
    if (picked.length == limit) break;
    if (!picked.contains(candidate)) {
      picked.add(candidate);
    }
  }
  picked.sort((a, b) => b.score.compareTo(a.score));
  return picked;
}

CouponOfferDto? bestListedCoupon(Map<String, LocationOffersDto> offers) {
  CouponOfferDto? best;
  for (final found in offers.values) {
    for (final coupon in found.coupons) {
      if (best == null ||
          _score(coupon.isFreeDelivery, coupon.isPercentage, coupon.value) >
              _score(best.isFreeDelivery, best.isPercentage, best.value)) {
        best = coupon;
      }
    }
  }
  return best;
}

int _score(bool freeDelivery, bool percentage, int value) {
  if (freeDelivery) return 30000;
  return percentage ? 20000 + value : 10000 + value ~/ 100;
}
