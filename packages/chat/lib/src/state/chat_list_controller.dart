import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_conversation.dart';
import '../models/chat_event.dart';
import '../models/chat_event_type.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import 'chat_api_provider.dart';
import 'chat_socket_provider.dart';

class ChatListController extends AutoDisposeAsyncNotifier<List<ChatConversation>> {
  bool _disposed = false;
  int _chatsRead = 0;

  @override
  Future<List<ChatConversation>> build() async {
    _disposed = false;
    final socket = ref.read(chatSocketProvider);
    final subscriptions = [
      socket.events.listen(_onEvent),
      socket.connection.where((connected) => connected).listen((_) => refresh()),
    ];
    ref.onDispose(() {
      _disposed = true;
      for (final subscription in subscriptions) {
        subscription.cancel();
      }
    });
    return ref.read(chatApiProvider).conversations();
  }

  Future<void> refresh() async {
    final chatsRead = _chatsRead;
    final fresh = await AsyncValue.guard(() => ref.read(chatApiProvider).conversations());
    if (_disposed || !fresh.hasValue) return;
    if (chatsRead != _chatsRead) return refresh();
    state = fresh;
  }

  Future<void> delete(String conversationId) async {
    final before = state.value;
    if (before == null) return;
    state = AsyncData([
      for (final conversation in before)
        if (conversation.id != conversationId) conversation,
    ]);
    try {
      await ref.read(chatApiProvider).deleteConversation(conversationId);
    } catch (_) {
      if (!_disposed) state = AsyncData(before);
      rethrow;
    }
  }

  void markRead(String conversationId) {
    _chatsRead++;
    _update(conversationId, (conversation) => conversation.copyWith(unreadCount: 0));
  }

  void _onEvent(ChatEvent event) {
    final id = event.conversationId;
    if (id == null || !state.hasValue) return;
    switch (event.type) {
      case ChatEventType.message:
        _onMessage(id, event);
      case ChatEventType.conversationEnded:
        _update(id, (conversation) => conversation.copyWith(ended: true, canSend: false, blockedCode: 'CHAT_ENDED'));
      case ChatEventType.presence:
        _updateWhere(
          (conversation) => conversation.id == id && conversation.counterpart.role == event.role,
          (conversation) => conversation.copyWith(counterpart: conversation.counterpart.copyWith(online: event.online)),
        );
      case ChatEventType.delivered || ChatEventType.read || ChatEventType.typing:
        return;
    }
  }

  void _onMessage(String id, ChatEvent event) {
    final message = event.message;
    final known = state.value!.any((conversation) => conversation.id == id);
    if (message == null || !known) {
      unawaited(refresh());
      return;
    }
    _update(
      id,
      (conversation) => conversation.copyWith(
        lastMessage: message,
        lastSequence: message.sequence,
        lastMessageAt: message.createdAt,
        unreadCount: _unreadAfter(message, conversation.unreadCount),
      ),
    );
    _promoteToTop(id);
  }

  int _unreadAfter(ChatMessage message, int unread) {
    if (message.needsAttention) return unread + 1;
    return message.kind == ChatMessageKind.call ? unread : 0;
  }

  void _promoteToTop(String id) {
    final list = [...state.value!];
    final index = list.indexWhere((conversation) => conversation.id == id);
    if (index <= 0) return;
    final conversation = list.removeAt(index);
    final insertAt = list.isNotEmpty && list.first.isSupport && !conversation.isSupport ? 1 : 0;
    list.insert(insertAt, conversation);
    state = AsyncData(list);
  }

  void _update(String id, ChatConversation Function(ChatConversation) change) {
    _updateWhere((conversation) => conversation.id == id, change);
  }

  void _updateWhere(bool Function(ChatConversation) test, ChatConversation Function(ChatConversation) change) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([for (final conversation in current) test(conversation) ? change(conversation) : conversation]);
  }
}

final chatListProvider = AsyncNotifierProvider.autoDispose<ChatListController, List<ChatConversation>>(
  ChatListController.new,
);
