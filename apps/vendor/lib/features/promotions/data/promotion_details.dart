import 'discount_details.dart';
import 'discount_terms.dart';
import 'offer_kind.dart';
import 'offer_period.dart';
import 'promotion_audience.dart';

class PromotionDetails extends DiscountDetails {
  const PromotionDetails({
    required this.name,
    required this.audience,
    required super.terms,
    required super.period,
    this.locationIds = const [],
    this.budget,
    super.description,
    super.campaignId,
    super.customerLimit,
    super.totalLimit,
  });

  factory PromotionDetails.fromJson(Map<String, dynamic> json) => PromotionDetails(
    name: json['name'] as String,
    audience: PromotionAudience.fromApi(json['audience'] as String),
    terms: DiscountTerms.fromJson(json),
    period: OfferPeriod.fromJson(json),
    locationIds: json['scope'] == _someLocations ? (json['locationIds'] as List<dynamic>).cast<String>() : const [],
    budget: (json['totalBudget'] as num?)?.toInt(),
    description: json['description'] as String?,
    campaignId: json['campaignId'] as String?,
    customerLimit: (json['perCustomerLimit'] as num?)?.toInt(),
    totalLimit: (json['totalUsageLimit'] as num?)?.toInt(),
  );

  static const _someLocations = 'LOCATIONS';
  static const _wholeBusiness = 'BUSINESS';

  final String name;
  final PromotionAudience audience;
  final List<String> locationIds;
  final int? budget;

  @override
  OfferKind get kind => OfferKind.promotion;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'name': name,
    'audience': audience.apiName,
    'scope': locationIds.isEmpty ? _wholeBusiness : _someLocations,
    'locationIds': locationIds,
    'perCustomerLimit': customerLimit,
    'totalUsageLimit': totalLimit,
    'totalBudget': budget,
  };
}
