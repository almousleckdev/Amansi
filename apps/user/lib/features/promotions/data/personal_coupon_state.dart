enum PersonalCouponState {
  available('AVAILABLE'),
  used('USED'),
  expired('EXPIRED');

  const PersonalCouponState(this.apiValue);

  final String apiValue;

  static PersonalCouponState parse(String? value) =>
      values.firstWhere((state) => state.apiValue == value, orElse: () => expired);
}
