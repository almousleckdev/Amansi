class CustomerPushTypes {
  const CustomerPushTypes._();

  static const riderArrived = 'RIDER_ARRIVED';
  static const _aboutAConversation = {'CHAT_MESSAGE', 'MISSED_CALL'};
  static const _aboutTheDelivery = {'RIDER_ASSIGNED', 'RIDER_AT_RESTAURANT', 'ORDER_PICKED_UP', riderArrived};

  static bool isAboutAConversation(String type) => _aboutAConversation.contains(type);

  static bool isAboutTheDelivery(String type) => _aboutTheDelivery.contains(type);
}
