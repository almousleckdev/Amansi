import 'discount_terms.dart';
import 'offer_details.dart';

abstract class DiscountDetails extends OfferDetails {
  const DiscountDetails({
    required super.period,
    required this.terms,
    this.description,
    this.campaignId,
    this.customerLimit,
    this.totalLimit,
  });

  final DiscountTerms terms;
  final String? description;
  final String? campaignId;
  final int? customerLimit;
  final int? totalLimit;

  @override
  Map<String, dynamic> toJson() => {
    ...terms.toJson(),
    ...period.toJson(),
    'description': description,
    'campaignId': campaignId,
  };
}
