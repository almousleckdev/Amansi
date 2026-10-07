enum NotificationType {
  newDeliveryOffer('NEW_DELIVERY_OFFER'),
  earningAdded('EARNING_ADDED'),
  withdrawalPaid('WITHDRAWAL_PAID'),
  withdrawalRejected('WITHDRAWAL_REJECTED'),
  deliveryCancelled('DELIVERY_CANCELLED');

  const NotificationType(this.apiValue);

  final String apiValue;

  static NotificationType? tryParse(String value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
