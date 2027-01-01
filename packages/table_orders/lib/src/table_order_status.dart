enum TableOrderStatus {
  pendingPayment('PENDING_PAYMENT'),
  placed('PLACED'),
  accepted('ACCEPTED'),
  preparing('PREPARING'),
  served('SERVED'),
  rejected('REJECTED'),
  cancelled('CANCELLED');

  const TableOrderStatus(this.apiValue);

  final String apiValue;

  bool get isInKitchen => this == accepted || this == preparing;

  bool get isClosedWithoutMeal => this == rejected || this == cancelled;

  static TableOrderStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);
}
