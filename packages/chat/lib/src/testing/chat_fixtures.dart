import '../../amansi_chat.dart';

final DateTime chatNow = DateTime.utc(2026, 10, 8, 12);

ChatMessage chatMessage({
  required int sequence,
  String body = 'hello',
  bool mine = false,
  ChatRole sender = ChatRole.vendor,
  ChatMessageStatus status = ChatMessageStatus.sent,
  String conversationId = 'c-1',
  String? clientMessageId,
  DateTime? createdAt,
  ChatMessageKind kind = ChatMessageKind.text,
  String? imageUrl,
  ChatVoiceNote? voice,
  String? orderReference,
}) => ChatMessage(
  id: 'm-$sequence',
  conversationId: conversationId,
  sequence: sequence,
  senderRole: mine ? ChatRole.customer : sender,
  mine: mine,
  kind: kind,
  body: body,
  imageUrl: imageUrl,
  voice: voice,
  createdAt: createdAt ?? chatNow.add(Duration(minutes: sequence)),
  clientMessageId: clientMessageId ?? 'client-$sequence',
  status: status,
  orderReference: orderReference,
);

ChatConversation chatConversation({
  String id = 'c-1',
  bool isSupport = false,
  bool ended = false,
  bool canSend = true,
  String? blockedCode,
  ChatRole counterpartRole = ChatRole.vendor,
  String name = 'Le Jardin',
  bool online = false,
  int unread = 0,
  int lastSequence = 0,
  ChatMessage? last,
  String? orderReference = 'AMS-1',
}) => ChatConversation(
  id: id,
  isSupport: isSupport,
  orderId: isSupport ? null : 'o-1',
  orderReference: isSupport ? null : orderReference,
  ended: ended,
  canSend: canSend,
  blockedCode: blockedCode,
  counterpart: ChatCounterpart(
    role: isSupport ? ChatRole.support : counterpartRole,
    displayName: isSupport ? 'Naddina Support' : name,
    online: isSupport || online,
  ),
  lastMessage: last,
  unreadCount: unread,
  lastSequence: lastSequence,
  lastMessageAt: last?.createdAt,
);
