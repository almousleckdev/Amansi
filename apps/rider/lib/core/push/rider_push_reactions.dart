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

  final BuildContext context;
  final WidgetRef ref;

  void onArrival(PushTap push) {
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationListProvider);
    if (push.type == _offerType) ref.invalidate(currentOfferProvider);
    ref.invalidate(currentDeliveryProvider);
  }

  void onTap(PushTap push) {
    onArrival(push);
    if (!context.mounted) return;
    if (push.type == _offerType) {
      ref.read(riderTabProvider.notifier).state = RiderTab.home;
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
  }
}
