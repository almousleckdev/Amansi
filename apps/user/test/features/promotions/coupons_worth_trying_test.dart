import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/promotions/application/coupons_worth_trying.dart';
import 'package:user_app/features/promotions/data/personal_coupon_state.dart';

import 'support/fake_promotions_repository.dart';

void main() {
  test('the coupon that saves the most comes first, and the one that ends first wins a tie', () {
    final coupons = [
      buildCustomerCoupon(code: 'SMALL', value: 500),
      buildCustomerCoupon(code: 'LATE', validUntil: DateTime.utc(2027, 2, 1)),
      buildCustomerCoupon(code: 'EARLY', validUntil: DateTime.utc(2027, 1, 2)),
      buildCustomerCoupon(code: 'PERCENT', kind: 'PERCENTAGE', value: 5000, maxDiscount: 1500),
    ];

    expect(couponsWorthTrying(coupons, 6000).map((coupon) => coupon.code), ['PERCENT', 'EARLY', 'LATE']);
  });

  test('a coupon that is used, ended or above the basket is left out', () {
    final coupons = [
      buildCustomerCoupon(code: 'USED', state: PersonalCouponState.used),
      buildCustomerCoupon(code: 'ENDED', state: PersonalCouponState.expired),
      buildCustomerCoupon(code: 'TOOHIGH', minimumOrder: 6001),
      buildCustomerCoupon(code: 'EXACT', minimumOrder: 6000),
    ];

    expect(couponsWorthTrying(coupons, 6000).map((coupon) => coupon.code), ['EXACT']);
  });

  test('a coupon never saves more than the basket', () {
    expect(buildCustomerCoupon(value: 2000, minimumOrder: null).expectedSavingOn(1500), 1500);
  });
}
