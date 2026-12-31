import 'coupon_details.dart';
import 'discount_offer.dart';
import 'offer_record.dart';

class Coupon extends DiscountOffer {
  const Coupon(super.record, this.details);

  factory Coupon.fromJson(Map<String, dynamic> json) =>
      Coupon(OfferRecord.fromJson(json), CouponDetails.fromJson(json));

  @override
  final CouponDetails details;

  @override
  String get title => details.code;
}
