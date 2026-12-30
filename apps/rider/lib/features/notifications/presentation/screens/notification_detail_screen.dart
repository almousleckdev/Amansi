import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/rider_tab.dart';
import '../../../../app/rider_tab_provider.dart';
import '../../../../core/widgets/rider_page.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../../data/notification_type.dart';
import '../notification_content.dart';

class NotificationDetailScreen extends ConsumerWidget {
  const NotificationDetailScreen({super.key, required this.notification});

  final NotificationDto notification;

  (String, RiderTab)? _destination(AppLocalizations l10n) => switch (notification.type) {
    NotificationType.earningAdded ||
    NotificationType.tipReceived ||
    NotificationType.withdrawalPaid ||
    NotificationType.withdrawalRejected => (l10n.notificationOpenEarnings, RiderTab.earnings),
    NotificationType.deliveryCancelled => (l10n.notificationOpenDeliveries, RiderTab.orders),
    NotificationType.newDeliveryOffer ||
    NotificationType.deliveryAssignedByAdmin ||
    NotificationType.deliveryCodeUnlocked ||
    NotificationType.driverSetOffline ||
    NotificationType.applicationApproved ||
    NotificationType.applicationRejected ||
    NotificationType.accountSuspended ||
    NotificationType.accountReactivated ||
    NotificationType.accountDeactivated => (l10n.notificationOpenHome, RiderTab.home),
    NotificationType.supportRequestResolved || null => null,
  };

  void _goTo(BuildContext context, WidgetRef ref, RiderTab tab) {
    ref.read(riderTabProvider.notifier).state = tab;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = NotificationContent.of(context, notification);
    final params = notification.params;
    final distance = content.distance;
    final destination = _destination(l10n);
    return RiderPage(
      title: l10n.notificationDetailTitle,
      showBack: true,
      body: AmansiNoticeDetails(
        icon: content.icon,
        color: content.color,
        title: content.title,
        body: content.body,
        facts: [
          (l10n.notificationFactDate, amansiMomentLabel(context, notification.createdAt, ref.watch(clockProvider)())),
          (l10n.notificationFactOrder, params['orderReference']),
          (l10n.notificationFactRestaurant, params['pickupName']),
          (l10n.notificationFactDistance, distance == null ? null : '$distance km'),
          (l10n.notificationFactAmount, content.amount),
          (l10n.notificationFactReason, params['reason']),
        ],
        actionLabel: destination?.$1,
        onAction: destination == null ? null : () => _goTo(context, ref, destination.$2),
      ),
    );
  }
}
