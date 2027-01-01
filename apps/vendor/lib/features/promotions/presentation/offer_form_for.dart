import 'package:flutter/widgets.dart';

import '../data/coupon.dart';
import '../data/offer.dart';
import '../data/offer_kind.dart';
import '../data/promotion.dart';
import 'screens/offer_form_screen.dart';
import 'screens/promotion_occasion_screen.dart';

Widget offerFormFor(OfferKind kind, {Offer? offer}) => switch (kind) {
  OfferKind.promotion => PromotionOccasionScreen(promotion: offer as Promotion?),
  OfferKind.coupon => OfferFormScreen.coupon(coupon: offer as Coupon?),
  OfferKind.campaign => const OfferFormScreen.campaign(),
};
