import 'campaign_details.dart';
import 'offer.dart';
import 'offer_record.dart';

class Campaign extends Offer {
  const Campaign(super.record, this.details, {required this.promotions, required this.coupons});

  factory Campaign.fromJson(Map<String, dynamic> json) => Campaign(
    OfferRecord.fromJson(json),
    CampaignDetails.fromJson(json),
    promotions: (json['promotions'] as num).toInt(),
    coupons: (json['coupons'] as num).toInt(),
  );

  @override
  final CampaignDetails details;
  final int promotions;
  final int coupons;

  @override
  String get title => details.name;

  @override
  String? get description => details.objective;

  @override
  bool get canEdit => false;
}
