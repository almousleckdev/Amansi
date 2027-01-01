import 'package:vendor_app/features/promotions/data/campaign.dart';
import 'package:vendor_app/features/promotions/data/campaign_details.dart';
import 'package:vendor_app/features/promotions/data/coupon.dart';
import 'package:vendor_app/features/promotions/data/coupon_details.dart';
import 'package:vendor_app/features/promotions/data/discount_kind.dart';
import 'package:vendor_app/features/promotions/data/discount_terms.dart';
import 'package:vendor_app/features/promotions/data/offer_period.dart';
import 'package:vendor_app/features/promotions/data/offer_record.dart';
import 'package:vendor_app/features/promotions/data/offer_status.dart';
import 'package:vendor_app/features/promotions/data/promotion.dart';
import 'package:vendor_app/features/promotions/data/promotion_audience.dart';
import 'package:vendor_app/features/promotions/data/promotion_details.dart';
import 'package:vendor_app/features/promotions/data/promotion_hours.dart';
import 'package:vendor_app/features/promotions/data/promotion_occasion.dart';
import 'package:vendor_app/features/promotions/data/promotion_selection.dart';

import 'test_orders.dart';

final testPeriod = OfferPeriod(start: noon.subtract(const Duration(days: 1)), end: noon.add(const Duration(days: 30)));

const testTerms = DiscountTerms(kind: DiscountKind.percentage, value: 2000, minimumOrder: 5000);

OfferRecord testRecord(
  String id, {
  OfferStatus status = OfferStatus.active,
  String? rejectionReason,
  bool pausedByPlatform = false,
  int uses = 0,
  int amountGiven = 0,
  int? sales,
  int? newCustomers,
  String? pauseReason,
}) => OfferRecord(
  id: id,
  status: status,
  rejectionReason: rejectionReason,
  pausedByPlatform: pausedByPlatform,
  uses: uses,
  amountGiven: amountGiven,
  sales: sales,
  newCustomers: newCustomers,
  pauseReason: pauseReason,
);

Promotion testPromotion({
  OfferRecord? record,
  String name = 'Midi à petit prix',
  DiscountTerms terms = testTerms,
  OfferPeriod? period,
  List<String> locationIds = const [],
  String? campaignId,
  PromotionOccasion occasion = PromotionOccasion.other,
  PromotionSelection selection = const PromotionSelection.wholeMenu(),
  PromotionHours? hours,
}) => Promotion(
  record ?? testRecord('midi'),
  PromotionDetails(
    name: name,
    terms: terms,
    period: period ?? testPeriod,
    audience: PromotionAudience.everyone,
    locationIds: locationIds,
    campaignId: campaignId,
    occasion: occasion,
    selection: selection,
    hours: hours,
    customerLimit: 1,
  ),
);

Coupon testCoupon({OfferRecord? record, String code = 'BAMAKO10'}) => Coupon(
  record ?? testRecord('bamako'),
  CouponDetails(
    code: code,
    listed: true,
    terms: const DiscountTerms(kind: DiscountKind.fixed, value: 1000),
    period: testPeriod,
    customerLimit: 1,
  ),
);

Campaign testCampaign({OfferRecord? record, String name = 'Ramadan'}) => Campaign(
  record ?? testRecord('ramadan'),
  CampaignDetails(name: name, period: testPeriod),
  promotions: 2,
  coupons: 1,
);
