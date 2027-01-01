import 'chat_booking.dart';
import 'chat_counterpart.dart';
import 'chat_message.dart';
import 'chat_role.dart';

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.isSupport,
    required this.ended,
    required this.canSend,
    required this.counterpart,
    required this.unreadCount,
    required this.lastSequence,
    this.orderId,
    this.orderReference,
    this.blockedCode,
    this.blockedMessage,
    this.lastMessage,
    this.lastMessageAt,
    this.booking,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    final last = json['lastMessage'] as Map<String, dynamic>?;
    final lastAt = json['lastMessageAt'] as String?;
    return ChatConversation(
      id: json['id'] as String,
      isSupport: json['kind'] == 'SUPPORT',
      orderId: json['orderId'] as String?,
      orderReference: json['orderReference'] as String?,
      ended: json['status'] == 'ENDED',
      canSend: json['canSend'] as bool? ?? false,
      blockedCode: json['blockedCode'] as String?,
      blockedMessage: json['blockedMessage'] as String?,
      counterpart: ChatCounterpart.fromJson(json['counterpart'] as Map<String, dynamic>),
      lastMessage: last == null ? null : ChatMessage.fromJson(last),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      lastSequence: (json['lastSequence'] as num?)?.toInt() ?? 0,
      lastMessageAt: lastAt == null ? null : DateTime.parse(lastAt),
      booking: switch (json['booking']) {
        final Map<String, dynamic> booking => ChatBooking.fromJson(booking),
        _ => null,
      },
    );
  }

  final String id;
  final bool isSupport;
  final String? orderId;
  final String? orderReference;
  final bool ended;
  final bool canSend;
  final String? blockedCode;
  final String? blockedMessage;
  final ChatCounterpart counterpart;
  final ChatMessage? lastMessage;
  final int unreadCount;
  final int lastSequence;
  final DateTime? lastMessageAt;
  final ChatBooking? booking;

  bool get isPastOrder => ended && !isSupport && orderReference != null;

  bool get canCall =>
      canSend && !isSupport && (counterpart.role == ChatRole.rider || counterpart.role == ChatRole.customer);

  ChatConversation copyWith({
    bool? ended,
    bool? canSend,
    String? blockedCode,
    ChatCounterpart? counterpart,
    ChatMessage? lastMessage,
    int? unreadCount,
    int? lastSequence,
    DateTime? lastMessageAt,
  }) => ChatConversation(
    id: id,
    isSupport: isSupport,
    orderId: orderId,
    orderReference: orderReference,
    ended: ended ?? this.ended,
    canSend: canSend ?? this.canSend,
    blockedCode: blockedCode ?? this.blockedCode,
    blockedMessage: blockedMessage,
    counterpart: counterpart ?? this.counterpart,
    lastMessage: lastMessage ?? this.lastMessage,
    unreadCount: unreadCount ?? this.unreadCount,
    lastSequence: lastSequence ?? this.lastSequence,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    booking: booking,
  );
}
