import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/return_to_first_screen.dart';
import '../../app/vendor_tab.dart';
import '../../app/vendor_tab_provider.dart';
import '../../features/table_service/presentation/providers/dining_room_provider.dart';
import '../../features/table_service/presentation/providers/table_visit_provider.dart';
import '../../features/account/data/business_status.dart';
import '../../features/account/presentation/vendor_account_provider.dart';
import '../../features/money/presentation/providers/subscription_provider.dart';
import '../../features/notifications/data/notification_type.dart';
import '../../features/bookings/presentation/refresh_bookings.dart';
import '../../features/notifications/presentation/notification_destination.dart';
import '../../features/notifications/presentation/open_notifications.dart';
import '../../features/promotions/presentation/refresh_offers.dart';
import '../../features/reviews/presentation/refresh_reviews.dart';
import '../../features/notifications/presentation/providers/notification_list_provider.dart';
import '../../features/notifications/presentation/providers/unread_count_provider.dart';
import '../../features/orders/presentation/open_order_by_id.dart';
import '../../features/orders/presentation/providers/order_board_provider.dart';
import '../providers/network_providers.dart';

class VendorPushReactions {
  const VendorPushReactions({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  bool get _isWorking => ref.read(vendorAccountProvider).valueOrNull?.status == BusinessStatus.active;

  bool shouldDisplay(PushTap push) {
    if (RingStyle.isNewOrder(push.type)) return false;
    final conversationId = push.conversationId;
    if (conversationId == null) return true;
    return !ref.read(chatSocketProvider).isConnected && !ref.exists(conversationProvider(conversationId));
  }

  void onArrival(PushTap push) {
    final type = NotificationType.tryParse(push.type);
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationListProvider);
    if (push.conversationId != null && _isWorking) {
      ref.invalidate(chatUnreadProvider);
      unawaited(ref.read(chatListProvider.notifier).refresh());
    }
    if (type == null) return;
    if (type.changesTheAccount) unawaited(ref.read(vendorAccountProvider.notifier).refreshQuietly());
    if (type.isAboutAnOrder && _isWorking) unawaited(ref.read(orderBoardProvider.notifier).refresh());
    if (type.isAboutATable && _isWorking) {
      unawaited(ref.read(orderBoardProvider.notifier).refresh());
      ref.invalidate(tableVisitProvider);
      ref.invalidate(diningRoomProvider);
    }
    if (type.isAboutABooking) unawaited(refreshBookings(ref));
    if (type == NotificationType.reviewReceived) unawaited(refreshReviews(ref));
    if (type.isAboutAnOffer) unawaited(refreshOffers(ref));
    if (type.isAboutTheSubscription && ref.exists(subscriptionProvider)) {
      unawaited(ref.read(subscriptionProvider.notifier).refreshQuietly());
    }
  }

  void onTap(PushTap push) {
    if (!context.mounted) return;
    onArrival(push);
    if (push.notificationId case final notificationId?) unawaited(_markRead(notificationId));
    if (!_isWorking) return;
    returnToFirstScreen(context);
    if (push.conversationId case final conversationId?) {
      _show(VendorTab.messages);
      unawaited(ChatNavigation.openConversation(context, conversationId));
    } else if (NotificationType.tryParse(push.type)?.isAboutAnOrder ?? false) {
      _show(VendorTab.orders);
      if (push.orderId case final orderId?) unawaited(_openOrder(orderId));
    } else if (notificationDestination(
          NotificationType.tryParse(push.type),
          ref.read(vendorAccountProvider).valueOrNull,
          visitId: push.visitId,
          partyId: push.data['partyId'],
        )
        case final destination?) {
      final isForOrders = NotificationType.tryParse(push.type)?.isAboutATable ?? false;
      _show(isForOrders ? VendorTab.orders : VendorTab.restaurant);
      unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => destination)));
    } else {
      openNotifications(context);
    }
  }

  void _show(VendorTab tab) => ref.read(vendorTabProvider.notifier).state = tab;

  Future<void> _markRead(String notificationId) async {
    try {
      await ref.read(notificationsRepositoryProvider).markRead(notificationId);
    } on ApiException {
      return;
    }
    if (context.mounted) ref.invalidate(unreadCountProvider);
  }

  Future<void> _openOrder(String orderId) async {
    try {
      await openOrderById(context, ref, orderId);
    } on ApiException {
      return;
    }
  }
}
