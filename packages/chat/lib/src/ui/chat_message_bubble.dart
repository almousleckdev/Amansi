import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../models/chat_counterpart.dart';
import '../models/chat_message.dart';
import '../models/chat_message_kind.dart';
import '../models/chat_send_state.dart';
import '../strings/chat_strings.dart';
import 'chat_message_image.dart';
import 'chat_message_status_icon.dart';
import 'chat_message_voice.dart';
import 'chat_sender_row.dart';
import 'chat_time_format.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.sender,
    required this.showAvatar,
    required this.onRetry,
  });

  static const radius = 16.0;

  final ChatMessage message;
  final ChatCounterpart sender;
  final bool showAvatar;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;
    final strings = ChatStrings.of(context);
    final foreground = mine ? Colors.white : AmansiColors.textPrimary;
    final failed = message.sendState == ChatSendState.failed;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.76),
      padding: EdgeInsets.all(message.kind == ChatMessageKind.image ? 4 : 10),
      decoration: BoxDecoration(
        color: mine ? AmansiColors.primary : AmansiColors.surfaceMuted,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(radius),
          topRight: const Radius.circular(radius),
          bottomLeft: Radius.circular(mine ? radius : 4),
          bottomRight: Radius.circular(mine ? 4 : radius),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message.kind == ChatMessageKind.image) ChatMessageImage(message: message),
          if (message.kind == ChatMessageKind.voice) ChatMessageVoice(message: message),
          if (message.body != null && message.body!.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: message.kind == ChatMessageKind.image ? 6 : 0, left: 4, right: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(message.body!, style: TextStyle(color: foreground, fontSize: 14, height: 1.3)),
              ),
            ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(right: 4, left: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ChatTimeFormat.clock(context, message.createdAt),
                  style: TextStyle(color: mine ? Colors.white70 : AmansiColors.textMuted, fontSize: 10),
                ),
                if (mine) ...[const SizedBox(width: 4), ChatMessageStatusIcon(message: message)],
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ChatSenderRow(sender: sender, mine: mine, showAvatar: showAvatar, child: bubble),
          if (failed)
            AmansiTappable(
              onTap: onRetry,
              child: Padding(
                padding: const EdgeInsets.only(top: 3, right: ChatSenderRow.avatarSize + AmansiSpacing.s),
                child: Text(strings.tapToRetry, style: const TextStyle(color: AmansiColors.danger, fontSize: 11)),
              ),
            ),
        ],
      ),
    );
  }
}
