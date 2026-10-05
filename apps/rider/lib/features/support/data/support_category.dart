enum SupportCategory {
  deliveryIssue('DELIVERY_ISSUE'),
  customerIssue('CUSTOMER_ISSUE'),
  restaurantIssue('RESTAURANT_ISSUE'),
  accident('ACCIDENT'),
  lostOrder('LOST_ORDER'),
  other('OTHER');

  const SupportCategory(this.apiValue);

  final String apiValue;
}
