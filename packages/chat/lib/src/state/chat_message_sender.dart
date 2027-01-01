import '../data/chat_api.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';

class ChatMessageSender {
  ChatMessageSender(this._api);

  final ChatApi _api;
  final Map<String, String> _uploads = {};

  Future<ChatMessage> send(ChatMessage message) async {
    final uploadId = await _upload(message);
    final sent = await _api.send(
      message.conversationId,
      clientMessageId: message.clientMessageId,
      kind: message.kind,
      body: message.body,
      imageId: message.kind == ChatMessageKind.image ? uploadId : null,
      voiceId: message.kind == ChatMessageKind.voice ? uploadId : null,
    );
    _uploads.remove(message.clientMessageId);
    return sent;
  }

  Future<String?> _upload(ChatMessage message) async {
    final done = _uploads[message.clientMessageId];
    if (done != null) return done;
    final uploadId = switch (message.kind) {
      ChatMessageKind.text || ChatMessageKind.call || ChatMessageKind.tableChanged => null,
      ChatMessageKind.image => (await _api.uploadImage(message.conversationId, message.localImagePath!)).imageId,
      ChatMessageKind.voice => await _api.uploadVoice(message.conversationId, message.voice!),
    };
    if (uploadId != null) _uploads[message.clientMessageId] = uploadId;
    return uploadId;
  }
}
