import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../booking/presentation/screens/booking_screen.dart';
import '../../../orders/presentation/screens/order_tracking_screen.dart';
import '../../../orders/presentation/screens/orders_screen.dart';
import '../../../referrals/presentation/screens/invite_friends_screen.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../../../table_visit/presentation/screens/table_visit_screen.dart';
import '../../data/notification_dto.dart';
import '../notification_content.dart';

class NotificationDetailScreen extends StatelessWidget {
  const NotificationDetailScreen({super.key, required this.notification});

  final NotificationDto notification;

  void _open(BuildContext context, Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    final content = NotificationContent.of(context, notification, now);
    final params = notification.params;
    final orderId = params['orderId'];
    final facts = [
      (l10n.notificationFactDate, amansiMomentLabel(context, notification.createdAt, now)),
      (l10n.notificationFactOrder, params['orderReference']),
      (l10n.notificationFactRestaurant, params['businessName']),
      (l10n.notificationFactReason, params['reason']),
      (l10n.notificationFactCoupon, params['couponCode']),
    ];
    final (actionLabel, destination) = switch ((orderId, params['bookingId'], params['locationId'])) {
      (final id?, _, _) => (l10n.notificationOpenOrder, OrderTrackingScreen(orderId: id)),
      _ when params['visitId'] != null => (l10n.tableSeeMyTable, TableVisitScreen(visitId: params['visitId']!)),
      _ when params['visitToReviewId'] != null => (
        l10n.reviewAction,
        const OrdersScreen(initialTab: OrdersScreen.toReviewTab),
      ),
      (_, final id?, _) => (l10n.notificationOpenBooking, BookingScreen(bookingId: id)),
      (_, _, final id?) => (l10n.notificationOpenRestaurant, RestaurantScreen(locationId: id)),
      _ when notification.type?.isAboutInvitations ?? false => (
        l10n.notificationOpenInvitations,
        const InviteFriendsScreen(),
      ),
      _ => (null, null),
    };
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.notificationDetailTitle),
      body: SafeArea(
        child: AmansiNoticeDetails(
          icon: content.icon,
          color: content.color,
          title: content.title,
          body: content.body,
          facts: facts,
          actionLabel: actionLabel,
          onAction: destination == null ? null : () => _open(context, destination),
        ),
      ),
    );
  }
}
