import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_api_exception.dart';
import '../models/chat_event.dart';
import '../models/chat_event_type.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../models/chat_message_status.dart';
import '../models/chat_send_state.dart';
import 'chat_api_provider.dart';
import 'chat_clock_provider.dart';
import 'chat_id_generator_provider.dart';
import 'chat_list_controller.dart';
import 'chat_message_ordering.dart';
import 'chat_self_role_provider.dart';
import 'chat_socket_provider.dart';
import 'chat_unread_controller.dart';
import 'conversation_state.dart';

class ConversationController extends AutoDisposeFamilyAsyncNotifier<ConversationState, String> {
  static const pageSize = 30;
  static const typingVisibleFor = Duration(seconds: 4);
  static const typingThrottle = Duration(seconds: 2);

  Timer? _typingTimer;
  DateTime? _lastTypingSent;
  int _readUpTo = 0;
  bool _disposed = false;
  final Map<String, String> _uploadedImages = {};

  @override
  Future<ConversationState> build(String arg) async {
    final socket = ref.read(chatSocketProvider);
    final subscriptions = [
      socket.events.where((event) => event.conversationId == arg).listen(_onEvent),
      socket.connection.where((connected) => connected).listen((_) => unawaited(_catchUp())),
    ];
    ref.onDispose(() {
      _disposed = true;
      _typingTimer?.cancel();
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    final api = ref.read(chatApiProvider);
    final conversation = await api.conversation(arg);
    final page = await api.messages(arg, limit: pageSize);
    Timer.run(() => unawaited(markRead()));
    return ConversationState(conversation: conversation, messages: page.items, hasMoreOlder: page.hasMore);
  }

  Future<void> sendText(String text) async {
    final body = text.trim();
    final current = state.value;
    if (body.isEmpty || current == null || !current.conversation.canSend) return;
    final clientId = ref.read(chatIdGeneratorProvider).next();
    _append(_pending(clientId, ChatMessageKind.text, body: body));
    await _deliver(clientId, ChatMessageKind.text, body: body);
  }

  Future<void> sendImage(String path) async {
    final current = state.value;
    if (current == null || !current.conversation.canSend) return;
    final clientId = ref.read(chatIdGeneratorProvider).next();
    _append(_pending(clientId, ChatMessageKind.image, localImagePath: path));
    await _deliver(clientId, ChatMessageKind.image, localImagePath: path);
  }

  Future<void> retry(String clientMessageId) async {
    final message = _find(clientMessageId);
    if (message == null || message.sendState != ChatSendState.failed) return;
    _replace(message.copyWith(sendState: ChatSendState.sending));
    await _deliver(clientMessageId, message.kind, body: message.body, localImagePath: message.localImagePath);
  }

  Future<void> loadOlder() async {
    final current = state.value;
    final before = current?.firstConfirmedSequence;
    if (current == null || current.loadingOlder || !current.hasMoreOlder || before == null) return;
    state = AsyncData(current.copyWith(loadingOlder: true));
    try {
      final page = await ref.read(chatApiProvider).messages(arg, before: before, limit: pageSize);
      if (_disposed) return;
      final latest = state.value!;
      state = AsyncData(
        latest.copyWith(
          messages: mergeChatMessages(latest.messages, page.items),
          hasMoreOlder: page.hasMore,
          loadingOlder: false,
        ),
      );
    } on ChatApiException {
      if (!_disposed) state = AsyncData(state.value!.copyWith(loadingOlder: false));
    }
  }

  Future<void> markRead() async {
    if (_disposed) return;
    final latest = state.value?.lastConfirmedSequence;
    if (latest == null || latest <= _readUpTo) return;
    _readUpTo = latest;
    try {
      await ref.read(chatApiProvider).markRead(arg, latest);
    } on ChatApiException {
      _readUpTo = 0;
      return;
    }
    if (_disposed) return;
    if (ref.exists(chatListProvider)) ref.read(chatListProvider.notifier).markRead(arg);
    unawaited(ref.read(chatUnreadProvider.notifier).refresh());
  }

  void typing() {
    final current = state.value;
    if (current == null || !current.conversation.canSend) return;
    final now = ref.read(chatClockProvider)();
    final last = _lastTypingSent;
    if (last != null && now.difference(last) < typingThrottle) return;
    _lastTypingSent = now;
    ref.read(chatSocketProvider).typing(arg);
  }

  ChatMessage _pending(String clientId, ChatMessageKind kind, {String? body, String? localImagePath}) =>
      ChatMessage.pending(
        conversationId: arg,
        clientMessageId: clientId,
        senderRole: ref.read(chatSelfRoleProvider),
        kind: kind,
        createdAt: ref.read(chatClockProvider)(),
        body: body,
        localImagePath: localImagePath,
      );

  Future<void> _deliver(String clientId, ChatMessageKind kind, {String? body, String? localImagePath}) async {
    final api = ref.read(chatApiProvider);
    try {
      String? imageId;
      if (kind == ChatMessageKind.image) {
        imageId = _uploadedImages[clientId];
        if (imageId == null) {
          imageId = (await api.uploadImage(arg, localImagePath!)).imageId;
          _uploadedImages[clientId] = imageId;
        }
      }
      final sent = await api.send(arg, clientMessageId: clientId, kind: kind, body: body, imageId: imageId);
      _uploadedImages.remove(clientId);
      if (!_disposed) _confirm(sent);
    } on ChatApiException catch (failure) {
      if (_disposed) return;
      if (failure.isEnded) _markEnded();
      final message = _find(clientId);
      if (message != null) _replace(message.copyWith(sendState: ChatSendState.failed));
    }
  }

  void _onEvent(ChatEvent event) {
    final current = state.value;
    if (current == null) return;
    switch (event.type) {
      case ChatEventType.message:
        _onMessage(event.message);
      case ChatEventType.typing:
        if (event.role == current.conversation.counterpart.role) _showTyping();
      case ChatEventType.presence:
        if (event.role == current.conversation.counterpart.role) {
          state = AsyncData(
            current.copyWith(
              conversation: current.conversation.copyWith(
                counterpart: current.conversation.counterpart.copyWith(online: event.online),
              ),
            ),
          );
        }
      case ChatEventType.delivered:
        _advanceStatus(ChatMessageStatus.delivered, event.sequence);
      case ChatEventType.read:
        _advanceStatus(ChatMessageStatus.read, event.sequence);
      case ChatEventType.conversationEnded:
        _markEnded();
    }
  }

  void _onMessage(ChatMessage? message) {
    if (message == null) return;
    if (message.mine) {
      _confirm(message);
      return;
    }
    _typingTimer?.cancel();
    final current = state.value!;
    state = AsyncData(
      current.copyWith(messages: mergeChatMessages(current.messages, [message]), counterpartTyping: false),
    );
    unawaited(markRead());
  }

  void _showTyping() {
    final current = state.value!;
    state = AsyncData(current.copyWith(counterpartTyping: true));
    _typingTimer?.cancel();
    _typingTimer = Timer(typingVisibleFor, () {
      final latest = state.value;
      if (latest != null) state = AsyncData(latest.copyWith(counterpartTyping: false));
    });
  }

  void _advanceStatus(ChatMessageStatus status, int? sequence) {
    final current = state.value!;
    if (sequence == null) return;
    state = AsyncData(
      current.copyWith(
        messages: [
          for (final message in current.messages)
            message.mine && message.isConfirmed && message.sequence! <= sequence && message.status.index < status.index
                ? message.copyWith(status: status)
                : message,
        ],
      ),
    );
  }

  void _markEnded() {
    final current = state.value!;
    state = AsyncData(
      current.copyWith(
        conversation: current.conversation.copyWith(
          ended: true,
          canSend: false,
          blockedCode: ChatApiException.endedCode,
        ),
      ),
    );
  }

  Future<void> _catchUp() async {
    final current = state.value;
    if (current == null) return;
    try {
      final api = ref.read(chatApiProvider);
      var after = current.lastConfirmedSequence ?? 0;
      var more = true;
      while (more) {
        final page = await api.messages(arg, after: after, limit: 50);
        if (_disposed) return;
        final latest = state.value!;
        state = AsyncData(latest.copyWith(messages: mergeChatMessages(latest.messages, page.items)));
        more = page.hasMore && page.items.isNotEmpty;
        if (page.items.isNotEmpty) after = page.items.last.sequence!;
      }
      final conversation = await api.conversation(arg);
      if (_disposed) return;
      state = AsyncData(state.value!.copyWith(conversation: conversation));
      unawaited(markRead());
    } on ChatApiException {
      return;
    }
  }

  void _append(ChatMessage message) {
    final current = state.value!;
    state = AsyncData(current.copyWith(messages: mergeChatMessages(current.messages, [message])));
  }

  void _confirm(ChatMessage message) {
    final current = state.value!;
    state = AsyncData(current.copyWith(messages: mergeChatMessages(current.messages, [message])));
  }

  void _replace(ChatMessage message) {
    final current = state.value!;
    state = AsyncData(
      current.copyWith(
        messages: [
          for (final existing in current.messages)
            existing.clientMessageId == message.clientMessageId ? message : existing,
        ],
      ),
    );
  }

  ChatMessage? _find(String clientMessageId) {
    for (final message in state.value?.messages ?? const <ChatMessage>[]) {
      if (message.clientMessageId == clientMessageId) return message;
    }
    return null;
  }
}

final conversationProvider = AsyncNotifierProvider.autoDispose
    .family<ConversationController, ConversationState, String>(ConversationController.new);
