import 'offer_details.dart';
import 'offer_kind.dart';
import 'offer_period.dart';

class CampaignDetails extends OfferDetails {
  const CampaignDetails({required this.name, required super.period, this.objective, this.budget});

  factory CampaignDetails.fromJson(Map<String, dynamic> json) => CampaignDetails(
    name: json['name'] as String,
    period: OfferPeriod.fromJson(json),
    objective: json['objective'] as String?,
    budget: (json['budget'] as num?)?.toInt(),
  );

  final String name;
  final String? objective;
  final int? budget;

  @override
  OfferKind get kind => OfferKind.campaign;

  @override
  Map<String, dynamic> toJson() => {...period.toJson(), 'name': name, 'objective': objective, 'budget': budget};
}
