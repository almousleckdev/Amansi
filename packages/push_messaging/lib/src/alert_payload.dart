import 'dart:convert';

import 'push_tap.dart';

class AlertPayload {
  const AlertPayload._();

  static String encode(PushTap alert) => jsonEncode({
    'type': alert.type,
    'notificationId': alert.notificationId,
    'conversationId': alert.conversationId,
    'orderId': alert.orderId,
    'bookingId': alert.bookingId,
  });

  static PushTap? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final json = jsonDecode(payload) as Map<String, dynamic>;
      return PushTap(
        type: json['type'] as String? ?? '',
        notificationId: json['notificationId'] as String?,
        conversationId: json['conversationId'] as String?,
        orderId: json['orderId'] as String?,
        bookingId: json['bookingId'] as String?,
      );
    } on FormatException {
      return null;
    }
  }
}
