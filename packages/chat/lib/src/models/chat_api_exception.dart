class ChatApiException implements Exception {
  const ChatApiException({required this.status, required this.message, this.code});

  static const endedCode = 'CHAT_ENDED';
  static const riderNotAssignedCode = 'CHAT_RIDER_NOT_ASSIGNED';
  static const beforePickupCode = 'CHAT_BEFORE_PICKUP';
  static const noOrderCode = 'CHAT_NO_ORDER';
  static const networkStatus = 0;

  final int status;
  final String? code;
  final String message;

  bool get isNetwork => status == networkStatus;
  bool get isEnded => code == endedCode;
  bool get isUnauthorized => status == 401 || status == 403;

  @override
  String toString() => 'ChatApiException($status, $code, $message)';
}
