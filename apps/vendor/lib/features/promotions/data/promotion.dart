import 'discount_offer.dart';
import 'offer_record.dart';
import 'promotion_details.dart';

class Promotion extends DiscountOffer {
  const Promotion(super.record, this.details);

  factory Promotion.fromJson(Map<String, dynamic> json) =>
      Promotion(OfferRecord.fromJson(json), PromotionDetails.fromJson(json));

  @override
  final PromotionDetails details;

  @override
  String get title => details.name;
}
