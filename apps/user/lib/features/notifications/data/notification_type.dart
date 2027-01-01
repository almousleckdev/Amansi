enum NotificationType {
  orderAccepted('ORDER_ACCEPTED'),
  orderRejected('ORDER_REJECTED'),
  orderPreparing('ORDER_PREPARING'),
  orderReady('ORDER_READY'),
  riderAssigned('RIDER_ASSIGNED'),
  riderAtRestaurant('RIDER_AT_RESTAURANT'),
  orderPickedUp('ORDER_PICKED_UP'),
  riderArrived('RIDER_ARRIVED'),
  orderDelivered('ORDER_DELIVERED'),
  orderRefunded('ORDER_REFUNDED'),
  orderCancelledByRestaurant('ORDER_CANCELLED_BY_RESTAURANT'),
  tableOrderAccepted('TABLE_ORDER_ACCEPTED'),
  tableOrderServed('TABLE_ORDER_SERVED'),
  tableOrderRefused('TABLE_ORDER_REFUSED'),
  tableOrderNoAnswer('TABLE_ORDER_NO_ANSWER'),
  bookingAccepted('BOOKING_ACCEPTED'),
  bookingDeclined('BOOKING_DECLINED'),
  bookingCancelledByRestaurant('BOOKING_CANCELLED_BY_RESTAURANT'),
  bookingUnanswered('BOOKING_UNANSWERED'),
  bookingTomorrow('BOOKING_TOMORROW'),
  bookingTableChanged('BOOKING_TABLE_CHANGED'),
  reviewReply('REVIEW_REPLY'),
  referralUnlocked('REFERRAL_UNLOCKED'),
  referralJoined('REFERRAL_JOINED'),
  referralRewarded('REFERRAL_REWARDED'),
  promotionNearby('PROMOTION_NEARBY'),
  restaurantOpenedNearby('RESTAURANT_OPENED_NEARBY'),
  orderCancelledNoAnswer('ORDER_CANCELLED_NO_ANSWER'),
  riderChanged('RIDER_CHANGED'),
  accountBlocked('CUSTOMER_BLOCKED'),
  accountUnblocked('CUSTOMER_UNBLOCKED');

  const NotificationType(this.apiValue);

  final String apiValue;

  bool get isAboutInvitations => const {referralUnlocked, referralJoined, referralRewarded}.contains(this);

  static NotificationType? tryParse(String value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
