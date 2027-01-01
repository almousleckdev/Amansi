import 'discount_details.dart';
import 'discount_terms.dart';
import 'offer_kind.dart';
import 'offer_period.dart';
import 'promotion_audience.dart';
import 'promotion_hours.dart';
import 'promotion_occasion.dart';
import 'promotion_selection.dart';

class PromotionDetails extends DiscountDetails {
  const PromotionDetails({
    required this.name,
    required this.audience,
    required super.terms,
    required super.period,
    this.locationIds = const [],
    this.budget,
    this.occasion = PromotionOccasion.other,
    this.selection = const PromotionSelection.wholeMenu(),
    this.hours,
    this.feastId,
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
    occasion: PromotionOccasion.fromApi(json['occasion'] as String),
    selection: PromotionSelection.fromJson(json),
    hours: PromotionHours.fromJson(json),
    feastId: json['feastId'] as String?,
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
  final PromotionOccasion occasion;
  final PromotionSelection selection;
  final PromotionHours? hours;
  final String? feastId;

  PromotionDetails repeatedFrom(DateTime start) => PromotionDetails(
    name: name,
    audience: audience,
    terms: terms,
    period: period.startingAt(start),
    locationIds: locationIds,
    budget: budget,
    occasion: occasion,
    selection: selection,
    hours: hours,
    description: description,
    customerLimit: customerLimit,
    totalLimit: totalLimit,
  );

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
    'occasion': occasion.apiName,
    'feastId': feastId,
    ...selection.toJson(),
    ...?hours?.toJson(),
  };
}
