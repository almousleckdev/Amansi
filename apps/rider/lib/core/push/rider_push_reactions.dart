import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/network_providers.dart';
import '../../app/rider_tab.dart';
import '../../app/rider_tab_provider.dart';
import '../../features/dispatch/presentation/providers/current_delivery_controller.dart';
import '../../features/dispatch/presentation/providers/current_offer_provider.dart';
import '../../features/notifications/presentation/providers/notification_list_controller.dart';
import '../../features/notifications/presentation/providers/unread_count_provider.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import 'rider_push_types.dart';

class RiderPushReactions {
  RiderPushReactions({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  bool shouldDisplay(PushTap push) {
    if (push.type == RiderPushTypes.newOffer) return false;
    final conversationId = push.conversationId;
    if (!RiderPushTypes.isAboutAConversation(push.type) || conversationId == null) return true;
    return !ref.exists(conversationProvider(conversationId));
  }

  void onArrival(PushTap push) {
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationListProvider);
    if (push.type == RiderPushTypes.newOffer) ref.invalidate(currentOfferProvider);
    ref.invalidate(currentDeliveryProvider);
    ref.invalidate(chatUnreadProvider);
    if (ref.exists(chatListProvider)) ref.read(chatListProvider.notifier).refresh();
  }

  Future<void> _markRead(String notificationId) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await container.read(notificationsRepositoryProvider).markRead(notificationId);
    } on ApiException {
      return;
    }
    container.invalidate(unreadCountProvider);
  }

  void onTap(PushTap push) {
    onArrival(push);
    final notificationId = push.notificationId;
    if (context.mounted && notificationId != null) unawaited(_markRead(notificationId));
    if (!context.mounted) return;
    final conversationId = push.conversationId;
    if (RiderPushTypes.isAboutAConversation(push.type) && conversationId != null) {
      ChatNavigation.openConversation(context, conversationId);
      return;
    }
    if (RiderPushTypes.opensHome(push.type)) {
      ref.read(riderTabProvider.notifier).state = RiderTab.home;
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
  }
}
