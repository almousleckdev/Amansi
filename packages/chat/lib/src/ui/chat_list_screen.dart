import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../state/chat_clock_provider.dart';
import '../state/chat_list_controller.dart';
import '../strings/chat_strings.dart';
import 'chat_conversation_screen.dart';
import 'chat_error_view.dart';
import 'chat_past_orders_header.dart';
import 'chat_swipeable_tile.dart';

class ChatListScreen extends ConsumerStatefulWidget {
  const ChatListScreen({super.key});

  static const listKey = Key('chat_list');

  @override
  ConsumerState<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends ConsumerState<ChatListScreen> {
  bool _pastExpanded = false;

  void _open(String conversationId) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ChatConversationScreen(conversationId: conversationId)));
  }

  @override
  Widget build(BuildContext context) {
    final strings = ChatStrings.of(context);
    final async = ref.watch(chatListProvider);
    final now = ref.watch(chatClockProvider)();
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: strings.messagesTitle),
      body: async.when(
        loading: () => const ShimmerListView(itemCount: 6),
        error: (_, _) => ChatErrorView(onRetry: () => ref.invalidate(chatListProvider)),
        data: (conversations) {
          final current = conversations.where((conversation) => !conversation.isPastOrder).toList();
          final past = conversations.where((conversation) => conversation.isPastOrder).toList();
          return AmansiRefreshableList(
            key: ChatListScreen.listKey,
            onRefresh: () => ref.read(chatListProvider.notifier).refresh(),
            children: [
              for (final conversation in current)
                ChatSwipeableTile(conversation: conversation, now: now, onTap: () => _open(conversation.id)),
              if (past.isNotEmpty)
                ChatPastOrdersHeader(
                  label: strings.pastOrders(past.length),
                  expanded: _pastExpanded,
                  onTap: () => setState(() => _pastExpanded = !_pastExpanded),
                ),
              if (_pastExpanded)
                for (final conversation in past)
                  ChatSwipeableTile(conversation: conversation, now: now, onTap: () => _open(conversation.id)),
            ],
          );
        },
      ),
    );
  }
}
