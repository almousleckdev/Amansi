enum CouponGiftReason {
  welcome('WELCOME'),
  comeBack('RETURN'),
  campaign('CAMPAIGN');

  const CouponGiftReason(this.apiValue);

  final String apiValue;

  static CouponGiftReason? parse(String? value) => values.where((reason) => reason.apiValue == value).firstOrNull;
}
