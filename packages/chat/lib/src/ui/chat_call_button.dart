import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_conversation.dart';
import '../state/chat_call_action_provider.dart';
import '../strings/chat_strings.dart';

class ChatCallButton extends ConsumerWidget {
  const ChatCallButton({super.key, required this.conversation});

  static const buttonKey = Key('chat_call_button');

  final ChatConversation conversation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final action = ref.watch(chatCallActionProvider);
    if (action == null || !conversation.canCall) return const SizedBox.shrink();
    return AmansiIconButton(
      key: buttonKey,
      icon: AmansiIcons.phone,
      tooltip: ChatStrings.of(context).call,
      onPressed: () => unawaited(action.start(context, conversation)),
    );
  }
}
