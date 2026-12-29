class RiderPushTypes {
  const RiderPushTypes._();

  static const newOffer = 'NEW_DELIVERY_OFFER';
  static const _aboutAConversation = {'CHAT_MESSAGE', 'MISSED_CALL'};
  static const _openHome = {newOffer, 'DELIVERY_ASSIGNED_BY_ADMIN', 'DELIVERY_CODE_UNLOCKED', 'DRIVER_SET_OFFLINE'};

  static bool isAboutAConversation(String type) => _aboutAConversation.contains(type);

  static bool opensHome(String type) => _openHome.contains(type);
}
