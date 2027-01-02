enum NotificationType {
  newOrder('NEW_ORDER'),
  orderCancelledByCustomer('ORDER_CANCELLED_BY_CUSTOMER'),
  riderAssigned('ORDER_RIDER_ASSIGNED'),
  riderAtRestaurant('ORDER_RIDER_AT_RESTAURANT'),
  orderHandedToRider('ORDER_HANDED_TO_RIDER'),
  orderReachedCustomer('ORDER_REACHED_CUSTOMER'),
  riderLeft('ORDER_RIDER_LEFT'),
  riderNotFound('ORDER_RIDER_NOT_FOUND'),
  orderUnanswered('ORDER_UNANSWERED'),
  newTableOrder('NEW_TABLE_ORDER'),
  tableOrderCancelled('TABLE_ORDER_CANCELLED_BY_CUSTOMER'),
  tableOrderUnanswered('TABLE_ORDER_UNANSWERED'),
  tableCashAsked('TABLE_CASH_ASKED'),
  tableBillPaid('TABLE_BILL_PAID'),
  tableJoinAsked('TABLE_JOIN_ASKED'),
  tableWaiterCalled('TABLE_WAITER_CALLED'),
  bookingRequested('NEW_BOOKING_REQUEST'),
  bookingChanged('BOOKING_CHANGED_BY_CUSTOMER'),
  bookingCancelled('BOOKING_CANCELLED_BY_CUSTOMER'),
  bookingStillWaiting('BOOKING_STILL_WAITING'),
  bookingConfirmed('BOOKING_CONFIRMED_BY_CUSTOMER'),
  bookingDaySummary('BOOKING_DAY_SUMMARY'),
  bookingInOneHour('BOOKING_IN_ONE_HOUR'),
  bookingAttendanceDue('BOOKING_ATTENDANCE_DUE'),
  partyRequested('PARTY_REQUESTED'),
  partyStillWaiting('PARTY_STILL_WAITING'),
  partyAccepted('PARTY_ACCEPTED'),
  partyCancelled('PARTY_CANCELLED'),
  reviewReceived('REVIEW_RECEIVED'),
  subscriptionDueSoon('SUBSCRIPTION_DUE_SOON'),
  subscriptionOverdue('SUBSCRIPTION_OVERDUE'),
  subscriptionLapsed('SUBSCRIPTION_LAPSED'),
  subscriptionPaid('SUBSCRIPTION_PAYMENT_RECORDED'),
  businessApproved('BUSINESS_APPROVED'),
  businessRejected('BUSINESS_REJECTED'),
  businessSuspended('BUSINESS_SUSPENDED'),
  businessReactivated('BUSINESS_REACTIVATED'),
  businessDeactivated('BUSINESS_DEACTIVATED'),
  offerApproved('OFFER_APPROVED'),
  offerRejected('OFFER_REJECTED'),
  offerPaused('OFFER_PAUSED');

  const NotificationType(this.apiValue);

  final String apiValue;

  bool get isAboutAnOrder => const {
    newOrder,
    orderCancelledByCustomer,
    riderAssigned,
    riderAtRestaurant,
    orderHandedToRider,
    orderReachedCustomer,
    riderLeft,
    riderNotFound,
    orderUnanswered,
  }.contains(this);

  bool get isAboutATable => const {
    newTableOrder,
    tableOrderCancelled,
    tableOrderUnanswered,
    tableCashAsked,
    tableBillPaid,
    tableJoinAsked,
    tableWaiterCalled,
  }.contains(this);

  bool get isAboutABooking => const {
    bookingRequested,
    bookingChanged,
    bookingCancelled,
    bookingStillWaiting,
    bookingConfirmed,
    bookingDaySummary,
    bookingInOneHour,
    bookingAttendanceDue,
    partyRequested,
    partyStillWaiting,
    partyAccepted,
    partyCancelled,
  }.contains(this);

  bool get isAboutAnOffer => const {offerApproved, offerRejected, offerPaused}.contains(this);

  bool get isAboutTheSubscription =>
      const {subscriptionDueSoon, subscriptionOverdue, subscriptionLapsed, subscriptionPaid}.contains(this);

  bool get changesTheAccount => const {
    subscriptionLapsed,
    subscriptionPaid,
    businessApproved,
    businessRejected,
    businessSuspended,
    businessReactivated,
    businessDeactivated,
  }.contains(this);

  static NotificationType? tryParse(String value) {
    for (final type in values) {
      if (type.apiValue == value) return type;
    }
    return null;
  }
}
