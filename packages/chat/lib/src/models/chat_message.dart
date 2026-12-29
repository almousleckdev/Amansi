import 'chat_call_note.dart';
import 'chat_call_outcome.dart';
import 'chat_message_kind.dart';
import 'chat_message_status.dart';
import 'chat_role.dart';
import 'chat_send_state.dart';
import 'chat_voice_note.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.sequence,
    required this.senderRole,
    required this.mine,
    required this.kind,
    required this.createdAt,
    required this.clientMessageId,
    this.body,
    this.imageUrl,
    this.voice,
    this.call,
    this.status = ChatMessageStatus.sent,
    this.sendState = ChatSendState.sent,
    this.localImagePath,
    this.orderReference,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json, {bool? mine, ChatRole? selfRole}) {
    final senderRole = ChatRole.parse(json['senderRole'] as String?);
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      sequence: (json['sequence'] as num).toInt(),
      senderRole: senderRole,
      mine: mine ?? json['mine'] as bool? ?? (selfRole != null && senderRole == selfRole),
      kind: ChatMessageKind.parse(json['kind'] as String?),
      body: json['body'] as String?,
      imageUrl: json['imageUrl'] as String?,
      voice: ChatVoiceNote.fromJson(json),
      call: ChatCallNote.fromJson(json),
      createdAt: DateTime.parse(json['createdAt'] as String),
      clientMessageId: json['clientMessageId'] as String,
      status: ChatMessageStatus.parse(json['status'] as String?),
      orderReference: json['orderReference'] as String?,
    );
  }

  factory ChatMessage.pending({
    required String conversationId,
    required String clientMessageId,
    required ChatRole senderRole,
    required ChatMessageKind kind,
    required DateTime createdAt,
    String? body,
    String? localImagePath,
    ChatVoiceNote? voice,
  }) => ChatMessage(
    id: clientMessageId,
    conversationId: conversationId,
    sequence: null,
    senderRole: senderRole,
    mine: true,
    kind: kind,
    createdAt: createdAt,
    clientMessageId: clientMessageId,
    body: body,
    sendState: ChatSendState.sending,
    localImagePath: localImagePath,
    voice: voice,
  );

  final String id;
  final String conversationId;
  final int? sequence;
  final ChatRole senderRole;
  final bool mine;
  final ChatMessageKind kind;
  final String? body;
  final String? imageUrl;
  final ChatVoiceNote? voice;
  final ChatCallNote? call;
  final DateTime createdAt;
  final String clientMessageId;
  final ChatMessageStatus status;
  final ChatSendState sendState;
  final String? localImagePath;
  final String? orderReference;

  bool get isConfirmed => sequence != null;

  bool get isMissedCall => !mine && call?.outcome == ChatCallOutcome.missed;

  bool get isUnansweredCall => call != null && call!.outcome != ChatCallOutcome.answered;

  bool get needsAttention => !mine && (kind != ChatMessageKind.call || isMissedCall);

  ChatMessage copyWith({ChatMessageStatus? status, ChatSendState? sendState}) => ChatMessage(
    id: id,
    conversationId: conversationId,
    sequence: sequence,
    senderRole: senderRole,
    mine: mine,
    kind: kind,
    createdAt: createdAt,
    clientMessageId: clientMessageId,
    body: body,
    imageUrl: imageUrl,
    voice: voice,
    call: call,
    status: status ?? this.status,
    sendState: sendState ?? this.sendState,
    localImagePath: localImagePath,
    orderReference: orderReference,
  );
}
