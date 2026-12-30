enum OrderStatus {
  placed('PLACED'),
  accepted('ACCEPTED'),
  preparing('PREPARING'),
  readyForPickup('READY_FOR_PICKUP'),
  delivered('DELIVERED'),
  rejected('REJECTED'),
  cancelled('CANCELLED');

  const OrderStatus(this.apiName);

  factory OrderStatus.fromApi(String name) => values.firstWhere(
    (status) => status.apiName == name,
    orElse: () => throw FormatException('unknown order status', name),
  );

  static const open = {placed, accepted, preparing, readyForPickup};
  static const closed = {delivered, rejected, cancelled};

  final String apiName;

  bool get isOpen => open.contains(this);
}
