import '../../../l10n/generated/app_localizations.dart';
import '../../home/data/storefront_location_dto.dart';
import '../data/coupon_offer_dto.dart';
import '../data/location_offers_dto.dart';
import '../presentation/promotion_label.dart';

class FeaturedOffer {
  const FeaturedOffer({required this.location, required this.label, required this.score});

  final StorefrontLocationDto location;
  final String label;
  final int score;
}

List<FeaturedOffer> featuredOffers(
  AppLocalizations l10n,
  List<StorefrontLocationDto> locations,
  Map<String, LocationOffersDto> offers,
  String localeName, {
  required int limit,
}) {
  final best = <FeaturedOffer>[];
  for (final location in locations.where((location) => location.canOrder && location.availability == 'OPEN')) {
    final promotions = [...?offers[location.id]?.promotions.where((promotion) => !promotion.newCustomersOnly)]
      ..sort(
        (a, b) => _score(
          b.isFreeDelivery,
          b.isPercentage,
          b.value,
        ).compareTo(_score(a.isFreeDelivery, a.isPercentage, a.value)),
      );
    final promotion = promotions.firstOrNull;
    if (promotion == null) continue;
    best.add(
      FeaturedOffer(
        location: location,
        label: shortPromotionLabel(l10n, promotion, localeName),
        score: _score(promotion.isFreeDelivery, promotion.isPercentage, promotion.value),
      ),
    );
  }
  best.sort((a, b) => b.score.compareTo(a.score));
  return best.take(limit).toList();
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
