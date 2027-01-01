import '../data/customer_coupon_dto.dart';

const _mostAttempts = 3;

List<CustomerCouponDto> couponsWorthTrying(List<CustomerCouponDto> coupons, int subtotal) {
  final usable = coupons.where((coupon) => coupon.coversOrderOf(subtotal)).toList()
    ..sort((first, second) {
      final bySaving = second.expectedSavingOn(subtotal).compareTo(first.expectedSavingOn(subtotal));
      return bySaving != 0 ? bySaving : first.validUntil.compareTo(second.validUntil);
    });
  return usable.take(_mostAttempts).toList();
}
