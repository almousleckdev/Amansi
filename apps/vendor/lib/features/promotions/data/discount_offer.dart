import 'discount_details.dart';
import 'discount_terms.dart';
import 'offer.dart';

abstract class DiscountOffer extends Offer {
  const DiscountOffer(super.record);

  @override
  DiscountDetails get details;

  @override
  String? get description => details.description;

  DiscountTerms get discount => details.terms;
}
