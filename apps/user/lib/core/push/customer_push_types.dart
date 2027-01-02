class CustomerPushTypes {
  const CustomerPushTypes._();

  static const riderArrived = 'RIDER_ARRIVED';
  static const visitReviewAsked = 'VISIT_REVIEW_ASKED';
  static const tableOpened = 'TABLE_OPENED';
  static const _aboutAConversation = {'CHAT_MESSAGE', 'MISSED_CALL'};

  static bool isAboutLoyalty(String type) => type.startsWith('LOYALTY_');

  static bool isAboutAConversation(String type) => _aboutAConversation.contains(type);
}
