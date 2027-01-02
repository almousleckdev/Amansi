enum CheckoutGiftState {
  used('USED'),
  dishNotOrdered('DISH_NOT_ORDERED'),
  notEnoughFood('NOT_ENOUGH_FOOD'),
  betterDiscount('BETTER_DISCOUNT');

  const CheckoutGiftState(this.apiValue);

  final String apiValue;

  static CheckoutGiftState? tryParse(String value) => values.where((state) => state.apiValue == value).firstOrNull;
}
