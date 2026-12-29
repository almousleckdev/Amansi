import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_call_outcome.dart';
import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import '../state/chat_call_action_provider.dart';
import '../strings/chat_strings.dart';
import 'chat_message_bubble.dart';
import 'chat_time_format.dart';

class ChatCallEntry extends ConsumerWidget {
  const ChatCallEntry({super.key, required this.message, required this.conversation});

  final ChatMessage message;
  final ChatConversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ChatStrings.of(context);
    final action = ref.watch(chatCallActionProvider);
    final missed = message.isMissedCall;
    final detail = _detail(strings);
    final callAgain = action != null && conversation.canCall && message.isUnansweredCall
        ? () => unawaited(action.start(context, conversation))
        : null;
    final tone = missed ? AmansiColors.danger : AmansiColors.textMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: AmansiSpacing.m),
      child: Align(
        alignment: message.mine ? Alignment.centerRight : Alignment.centerLeft,
        child: AmansiTappable(
          onTap: callAgain,
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.76),
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: 10),
            decoration: BoxDecoration(
              color: AmansiColors.surface,
              border: Border.all(color: AmansiColors.shimmerBase),
              borderRadius: BorderRadius.circular(ChatMessageBubble.radius),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AmansiIcon(_icon, color: tone, size: 20),
                    const SizedBox(width: AmansiSpacing.s),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            strings.callTitle(message),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: missed ? AmansiColors.danger : AmansiColors.textPrimary,
                            ),
                          ),
                          if (detail != null)
                            Text(detail, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AmansiSpacing.m),
                    Text(
                      ChatTimeFormat.clock(context, message.createdAt),
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 10),
                    ),
                  ],
                ),
                if (callAgain != null)
                  AmansiTextButton(label: message.mine ? strings.callAgain : strings.callBack, onPressed: callAgain),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AmansiIconData get _icon {
    if (message.isMissedCall) return AmansiIcons.missedCall;
    return message.mine ? AmansiIcons.outgoingCall : AmansiIcons.incomingCall;
  }

  String? _detail(ChatStrings strings) {
    final duration = message.call?.duration;
    return switch (message.call?.outcome) {
      ChatCallOutcome.answered =>
        duration == null ? strings.callAnswered : '${strings.callAnswered} · ${ChatTimeFormat.length(duration)}',
      ChatCallOutcome.rejected => strings.callRejected,
      ChatCallOutcome.missed => message.mine ? strings.callNoAnswer : null,
      ChatCallOutcome.failed || null => strings.callFailed,
    };
  }
}
