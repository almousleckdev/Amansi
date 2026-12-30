class CustomerPushTypes {
  const CustomerPushTypes._();

  static const riderArrived = 'RIDER_ARRIVED';
  static const _aboutAConversation = {'CHAT_MESSAGE', 'MISSED_CALL'};

  static bool isAboutAConversation(String type) => _aboutAConversation.contains(type);
}
