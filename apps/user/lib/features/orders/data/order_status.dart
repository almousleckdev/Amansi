
enum OrderStatus {
  pendingPayment('PENDING_PAYMENT'),
  placed('PLACED'),
  accepted('ACCEPTED'),
  rejected('REJECTED'),
  preparing('PREPARING'),
  readyForPickup('READY_FOR_PICKUP'),
  delivered('DELIVERED'),
  cancelled('CANCELLED');

  const OrderStatus(this.apiValue);

  final String apiValue;

  static OrderStatus parse(String value) => values.firstWhere((status) => status.apiValue == value);

  bool get isClosed => this == rejected || this == cancelled;

  bool get canBeRemovedFromHistory => this == delivered || isClosed;

  bool get isInProgress => !isClosed && this != delivered;

  bool get isActive => this == accepted || this == preparing || this == readyForPickup;

  bool get canBeCancelledByCustomer => this == pendingPayment || this == placed;

  bool get canBeCancelledAfterPayment => this == placed || isActive;

  bool get canChangeDeliveryDetails => this == placed || isActive;

  bool get isBeingPrepared => this == accepted || this == preparing;
}
