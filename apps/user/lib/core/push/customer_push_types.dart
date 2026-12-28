class CustomerPushTypes {
  const CustomerPushTypes._();

  static const riderArrived = 'RIDER_ARRIVED';
  static const chatMessage = 'CHAT_MESSAGE';
  static const _aboutTheDelivery = {'RIDER_ASSIGNED', 'RIDER_AT_RESTAURANT', 'ORDER_PICKED_UP', riderArrived};

  static bool isAboutTheDelivery(String type) => _aboutTheDelivery.contains(type);
}
