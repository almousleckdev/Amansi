import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_counterpart.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../state/conversation_state.dart';
import '../strings/chat_strings.dart';
import 'chat_call_entry.dart';
import 'chat_day_separator.dart';
import 'chat_message_bubble.dart';
import 'chat_note_pill.dart';
import 'chat_order_separator.dart';
import 'chat_time_format.dart';
import 'chat_unread_mark.dart';
import 'chat_unread_separator.dart';

class ChatMessageList extends StatefulWidget {
  const ChatMessageList({
    super.key,
    required this.state,
    required this.self,
    required this.now,
    required this.onLoadOlder,
    required this.onRetry,
  });

  static const listKey = Key('chat_message_list');
  static const loadMoreThreshold = 240.0;

  final ConversationState state;
  final ChatCounterpart self;
  final DateTime Function() now;
  final VoidCallback onLoadOlder;
  final void Function(String clientMessageId) onRetry;

  @override
  State<ChatMessageList> createState() => _ChatMessageListState();
}

class _ChatMessageListState extends State<ChatMessageList> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_nearTop);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _nearTop() {
    if (_scroll.hasClients && _scroll.position.extentAfter < ChatMessageList.loadMoreThreshold) {
      widget.onLoadOlder();
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.state.messages;
    final strings = ChatStrings.of(context);
    if (messages.isEmpty) {
      return Center(
        child: Text(strings.startTheConversation, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13)),
      );
    }
    final entries = _entries(context, messages);
    return ListView.builder(
      key: ChatMessageList.listKey,
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      itemCount: entries.length + (widget.state.loadingOlder ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == entries.length) {
          return const Padding(
            padding: EdgeInsets.all(AmansiSpacing.m),
            child: Center(child: ShimmerCircle(diameter: 18)),
          );
        }
        return entries[index];
      },
    );
  }

  List<Widget> _entries(BuildContext context, List<ChatMessage> messages) {
    final now = widget.now();
    final strings = ChatStrings.of(context);
    final widgets = <Widget>[];
    for (var index = 0; index < messages.length; index++) {
      final message = messages[index];
      if (index == 0 || !ChatTimeFormat.sameDay(messages[index - 1].createdAt, message.createdAt)) {
        widgets.add(ChatDaySeparator(label: ChatTimeFormat.dayLabel(context, message.createdAt, now)));
      }
      final reference = message.orderReference;
      if (reference != null && (index == 0 || reference != messages[index - 1].orderReference)) {
        widgets.add(ChatOrderSeparator(label: strings.orderLabel(reference)));
      }
      if (message.sequence != null && message.sequence == widget.state.firstUnreadSequence) {
        widgets.add(ChatUnreadSeparator(label: strings.unreadMessages(widget.state.unreadCount)));
      }
      final entry = _entry(message, showAvatar: _endsRun(messages, index));
      widgets.add(
        widget.state.isUnread(message) ? ChatUnreadMark(key: ValueKey(message.clientMessageId), child: entry) : entry,
      );
    }
    return widgets.reversed.toList(growable: false);
  }

  bool _endsRun(List<ChatMessage> messages, int index) {
    if (index == messages.length - 1) return true;
    final message = messages[index];
    final next = messages[index + 1];
    return next.kind.isNote || next.mine != message.mine || !ChatTimeFormat.sameDay(message.createdAt, next.createdAt);
  }

  Widget _entry(ChatMessage message, {required bool showAvatar}) {
    final key = ValueKey(message.clientMessageId);
    return switch (message.kind) {
      ChatMessageKind.call => ChatCallEntry(key: key, message: message, conversation: widget.state.conversation),
      ChatMessageKind.tableChanged => ChatNotePill(
        key: key,
        icon: AmansiIcons.table,
        label: ChatStrings.of(context).tableChanged(message),
      ),
      ChatMessageKind.text || ChatMessageKind.image || ChatMessageKind.voice => ChatMessageBubble(
        key: key,
        message: message,
        sender: message.mine ? widget.self : widget.state.conversation.counterpart,
        showAvatar: showAvatar,
        onRetry: () => widget.onRetry(message.clientMessageId),
      ),
    };
  }
}
