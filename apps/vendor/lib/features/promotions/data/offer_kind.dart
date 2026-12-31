enum OfferKind {
  promotion('promotions'),
  coupon('coupons'),
  campaign('campaigns');

  const OfferKind(this.apiPath);

  final String apiPath;
}
