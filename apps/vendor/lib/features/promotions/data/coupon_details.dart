import 'discount_details.dart';
import 'discount_terms.dart';
import 'offer_kind.dart';
import 'offer_period.dart';

class CouponDetails extends DiscountDetails {
  const CouponDetails({
    required this.code,
    required this.listed,
    required super.terms,
    required super.period,
    super.description,
    super.campaignId,
    super.customerLimit,
    super.totalLimit,
  });

  factory CouponDetails.fromJson(Map<String, dynamic> json) => CouponDetails(
    code: json['code'] as String,
    listed: json['listed'] as bool,
    terms: DiscountTerms.fromJson(json),
    period: OfferPeriod.fromJson(json),
    description: json['description'] as String?,
    campaignId: json['campaignId'] as String?,
    customerLimit: (json['usageLimitPerCustomer'] as num?)?.toInt(),
    totalLimit: (json['usageLimitTotal'] as num?)?.toInt(),
  );

  final String code;
  final bool listed;

  @override
  OfferKind get kind => OfferKind.coupon;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'code': code,
    'listed': listed,
    'usageLimitPerCustomer': customerLimit,
    'usageLimitTotal': totalLimit,
  };
}
