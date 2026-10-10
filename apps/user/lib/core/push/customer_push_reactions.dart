import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/notifications/presentation/providers/notifications_provider.dart';
import '../../features/notifications/presentation/providers/unread_count_provider.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/orders/presentation/providers/active_order_id_provider.dart';
import '../../features/orders/presentation/providers/order_history_provider.dart';
import '../../features/referrals/presentation/providers/invitation_overview_controller.dart';
import '../../features/referrals/presentation/providers/referral_rewards_provider.dart';
import '../../features/referrals/presentation/screens/invite_friends_screen.dart';

class CustomerPushReactions {
  CustomerPushReactions({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  bool shouldDisplay(PushTap push) {
    final conversationId = push.conversationId;
    if (push.type != 'CHAT_MESSAGE' || conversationId == null) return true;
    return !ref.exists(conversationProvider(conversationId));
  }

  void onArrival(PushTap push) {
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationsProvider);
    ref.invalidate(activeOrderIdProvider);
    ref.invalidate(orderHistoryProvider);
    ref.invalidate(invitationOverviewProvider);
    ref.invalidate(referralRewardsProvider);
    ref.invalidate(chatUnreadProvider);
    if (ref.exists(chatListProvider)) ref.read(chatListProvider.notifier).refresh();
  }

  void onTap(PushTap push) {
    onArrival(push);
    if (!context.mounted) return;
    final conversationId = push.conversationId;
    if (push.type == 'CHAT_MESSAGE' && conversationId != null) {
      ChatNavigation.openConversation(context, conversationId);
      return;
    }
    if (push.type.startsWith('REFERRAL_')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InviteFriendsScreen()));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
  }
}
