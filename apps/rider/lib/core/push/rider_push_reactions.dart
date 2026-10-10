import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/rider_tab.dart';
import '../../app/rider_tab_provider.dart';
import '../../features/dispatch/presentation/providers/current_delivery_controller.dart';
import '../../features/dispatch/presentation/providers/current_offer_provider.dart';
import '../../features/notifications/presentation/providers/notification_list_controller.dart';
import '../../features/notifications/presentation/providers/unread_count_provider.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';

class RiderPushReactions {
  RiderPushReactions({required this.context, required this.ref});

  static const _offerType = 'NEW_DELIVERY_OFFER';
  static const _homeTypes = {'NEW_DELIVERY_OFFER', 'DELIVERY_ASSIGNED_BY_ADMIN', 'DELIVERY_CODE_UNLOCKED'};

  final BuildContext context;
  final WidgetRef ref;

  bool shouldDisplay(PushTap push) {
    final conversationId = push.conversationId;
    if (push.type != 'CHAT_MESSAGE' || conversationId == null) return true;
    return !ref.exists(conversationProvider(conversationId));
  }

  void onArrival(PushTap push) {
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationListProvider);
    if (push.type == _offerType) ref.invalidate(currentOfferProvider);
    ref.invalidate(currentDeliveryProvider);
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
    if (_homeTypes.contains(push.type)) {
      ref.read(riderTabProvider.notifier).state = RiderTab.home;
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
  }
}
