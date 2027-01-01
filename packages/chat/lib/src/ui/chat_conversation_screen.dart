import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/chat_api_exception.dart';
import '../models/chat_counterpart.dart';
import '../models/chat_role.dart';
import '../state/chat_clock_provider.dart';
import '../state/chat_self_avatar_url_provider.dart';
import '../state/chat_self_role_provider.dart';
import '../state/conversation_controller.dart';
import '../strings/chat_strings.dart';
import 'chat_booking_card.dart';
import 'chat_call_button.dart';
import 'chat_composer.dart';
import 'chat_conversation_header.dart';
import 'chat_error_view.dart';
import 'chat_message_list.dart';
import 'chat_notice_banner.dart';
import '../voice/chat_playback_controller.dart';

class ChatConversationScreen extends ConsumerWidget {
  const ChatConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = conversationProvider(conversationId);
    final async = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    ref.watch(chatPlaybackProvider.notifier);
    final strings = ChatStrings.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        centerTitle: false,
        titleWidget: async.hasValue
            ? ChatConversationHeader(
                conversation: async.requireValue.conversation,
                typing: async.requireValue.counterpartTyping,
              )
            : const SizedBox.shrink(),
        actions: [if (async.hasValue) ChatCallButton(conversation: async.requireValue.conversation)],
      ),
      body: async.when(
        loading: () => const ShimmerListView(itemCount: 6),
        error: (_, _) => ChatErrorView(onRetry: () => ref.invalidate(provider)),
        data: (state) => Column(
          children: [
            if (state.conversation.booking case final booking?) ChatBookingCard(booking: booking),
            Expanded(
              child: ChatMessageList(
                state: state,
                self: ChatCounterpart(
                  role: ref.watch(chatSelfRoleProvider),
                  displayName: '',
                  avatarUrl: ref.watch(chatSelfAvatarUrlProvider),
                  online: false,
                ),
                now: ref.watch(chatClockProvider),
                onLoadOlder: controller.loadOlder,
                onRetry: controller.retry,
              ),
            ),
            if (state.conversation.canSend)
              ChatComposer(
                onSend: controller.sendText,
                onImage: controller.sendImage,
                onVoice: controller.sendVoice,
                onTyping: controller.typing,
                quickReplies: state.conversation.booking != null && ref.watch(chatSelfRoleProvider) == ChatRole.vendor
                    ? strings.bookingReplies
                    : const [],
              )
            else
              ChatNoticeBanner(text: _notice(strings, state.conversation.blockedCode)),
          ],
        ),
      ),
    );
  }

  String _notice(ChatStrings strings, String? code) => switch (code) {
    ChatApiException.endedCode => strings.endedNotice,
    ChatApiException.riderNotAssignedCode => strings.riderNotAssignedNotice,
    ChatApiException.beforePickupCode => strings.beforePickupNotice,
    _ => strings.cannotSendNotice,
  };
}
