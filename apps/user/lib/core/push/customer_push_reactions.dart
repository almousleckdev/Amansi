import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/booking/presentation/providers/table_watches_provider.dart';
import '../../features/booking/presentation/screens/booking_screen.dart';
import '../../features/booking/presentation/screens/my_bookings_screen.dart';
import '../../features/booking/presentation/screens/party_screen.dart';
import '../../features/loyalty/presentation/providers/customer_loyalty_provider.dart';
import '../../features/loyalty/presentation/screens/my_loyalty_screen.dart';
import '../../features/notifications/presentation/providers/notification_list_provider.dart';
import '../../features/notifications/presentation/providers/unread_count_provider.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/orders/presentation/providers/active_order_id_provider.dart';
import '../../features/orders/presentation/providers/announced_arrivals_provider.dart';
import '../../features/orders/presentation/providers/order_history_provider.dart';
import '../../features/orders/presentation/providers/order_tracking_provider.dart';
import '../../features/orders/presentation/providers/to_review_provider.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/promotions/presentation/providers/customer_coupons_provider.dart';
import '../../features/referrals/presentation/providers/invitation_overview_controller.dart';
import '../../features/referrals/presentation/providers/referral_rewards_provider.dart';
import '../../features/referrals/presentation/screens/invite_friends_screen.dart';
import '../../features/restaurant/presentation/open_restaurant.dart';
import '../../features/table_visit/presentation/open_table_visit.dart';
import '../../features/table_visit/presentation/providers/open_table_visits_provider.dart';
import '../../features/table_visit/presentation/providers/table_visit_provider.dart';
import '../order_progress/current_bookings_provider.dart';
import '../order_progress/order_progress_display_provider.dart';
import '../providers/network_providers.dart';
import 'customer_push_types.dart';

class CustomerPushReactions {
  CustomerPushReactions({required this.context, required this.ref});

  final BuildContext context;
  final WidgetRef ref;

  bool shouldDisplay(PushTap push) {
    if (ProgressSubject.ofPushType(push.type) != null) return false;
    final orderId = push.orderId;
    if (push.type == CustomerPushTypes.riderArrived && orderId != null) {
      return ref.read(announcedArrivalsProvider).add(orderId);
    }
    final conversationId = push.conversationId;
    if (!CustomerPushTypes.isAboutAConversation(push.type) || conversationId == null) return true;
    return !ref.exists(conversationProvider(conversationId));
  }

  void onArrival(PushTap push) {
    final card = OrderProgressCard.ofPush(push.data);
    if (card != null) unawaited(ref.read(orderProgressDisplayProvider).show(card));
    ref.invalidate(unreadCountProvider);
    ref.invalidate(notificationListProvider);
    ref.invalidate(activeOrderIdProvider);
    ref.invalidate(openTableVisitsProvider);
    ref.invalidate(tableVisitProvider);
    ref.invalidate(toReviewProvider);
    ref.invalidate(currentBookingsProvider);
    ref.invalidate(tableWatchesProvider);
    ref.invalidate(orderTrackingProvider);
    ref.invalidate(orderHistoryProvider);
    ref.invalidate(invitationOverviewProvider);
    ref.invalidate(referralRewardsProvider);
    ref.invalidate(customerCouponsProvider);
    ref.invalidate(customerLoyaltyProvider);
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
    if (CustomerPushTypes.isAboutAConversation(push.type) && conversationId != null) {
      ChatNavigation.openConversation(context, conversationId);
      return;
    }
    if (push.visitId case final visitId?) {
      openTableVisit(context, visitId);
      return;
    }
    if (push.type == CustomerPushTypes.visitReviewAsked) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const OrdersScreen(initialTab: OrdersScreen.toReviewTab)));
      return;
    }
    if (push.type == CustomerPushTypes.tableOpened) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyBookingsScreen()));
      return;
    }
    if (CustomerPushTypes.isAboutLoyalty(push.type)) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyLoyaltyScreen()));
      return;
    }
    if (push.data['partyId'] case final String partyId) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PartyScreen(partyId: partyId)));
      return;
    }
    final orderId = push.orderId;
    if (orderId != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: orderId)));
      return;
    }
    final bookingId = push.bookingId;
    if (bookingId != null) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingScreen(bookingId: bookingId)));
      return;
    }
    if (push.data['locationId'] case final String locationId) {
      unawaited(openRestaurant(context, locationId));
      return;
    }
    if (push.type.startsWith('REFERRAL_')) {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const InviteFriendsScreen()));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
  }
}
