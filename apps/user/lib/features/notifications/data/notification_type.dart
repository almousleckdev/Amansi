enum NotificationType {
  orderAccepted('ORDER_ACCEPTED'),
  orderRejected('ORDER_REJECTED'),
  orderPreparing('ORDER_PREPARING'),
  orderReady('ORDER_READY'),
  orderDelivered('ORDER_DELIVERED'),
  orderCancelledByRestaurant('ORDER_CANCELLED_BY_RESTAURANT'),
  bookingAccepted('BOOKING_ACCEPTED'),
  bookingDeclined('BOOKING_DECLINED'),
  bookingCancelledByRestaurant('BOOKING_CANCELLED_BY_RESTAURANT'),
  reviewReply('REVIEW_REPLY');

  const NotificationType(this.apiValue);

  final String apiValue;

  static NotificationType? tryParse(String value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
