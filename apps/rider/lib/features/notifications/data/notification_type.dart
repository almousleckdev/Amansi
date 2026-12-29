enum NotificationType {
  newDeliveryOffer('NEW_DELIVERY_OFFER'),
  earningAdded('EARNING_ADDED'),
  tipReceived('TIP_RECEIVED'),
  withdrawalPaid('WITHDRAWAL_PAID'),
  withdrawalRejected('WITHDRAWAL_REJECTED'),
  deliveryCancelled('DELIVERY_CANCELLED'),
  deliveryAssignedByAdmin('DELIVERY_ASSIGNED_BY_ADMIN'),
  deliveryCodeUnlocked('DELIVERY_CODE_UNLOCKED'),
  driverSetOffline('DRIVER_SET_OFFLINE'),
  applicationApproved('DRIVER_APPLICATION_APPROVED'),
  applicationRejected('DRIVER_APPLICATION_REJECTED');

  const NotificationType(this.apiValue);

  final String apiValue;

  static NotificationType? tryParse(String value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
