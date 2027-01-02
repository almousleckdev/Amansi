import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/notification_dto.dart';
import '../data/notification_type.dart';

class NotificationContent extends InboxNotice {
  const NotificationContent({
    required super.icon,
    required super.color,
    required super.title,
    required super.body,
    this.table,
  });

  factory NotificationContent.of(BuildContext context, NotificationDto notification, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final params = notification.params;
    String moment(String key) {
      final date = DateTime.tryParse(params[key] ?? '');
      return date == null ? '' : amansiMomentLabel(context, date, now);
    }

    final tableNumber = params['tableNumber'] ?? '';
    final guests = BookingStrings.of(context).guests(int.tryParse(params['partySize'] ?? '') ?? 0);
    final (icon, color, title, body) = switch (notification.type) {
      NotificationType.newOrder => (
        AmansiIcons.orders,
        AmansiColors.primary,
        l10n.notificationNewOrderTitle,
        l10n.notificationNewOrderMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.orderCancelledByCustomer => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderCancelledByCustomerTitle,
        l10n.notificationOrderCancelledByCustomerMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.riderAssigned => (
        AmansiIcons.bicycle,
        AmansiColors.primary,
        l10n.notificationRiderAssignedTitle,
        l10n.notificationRiderAssignedMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.riderAtRestaurant => (
        AmansiIcons.bicycle,
        AmansiColors.success,
        l10n.notificationRiderAtRestaurantTitle,
        l10n.notificationRiderAtRestaurantMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.orderHandedToRider => (
        AmansiIcons.bicycle,
        AmansiColors.primary,
        l10n.notificationOrderHandedToRiderTitle,
        l10n.notificationOrderHandedToRiderMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.orderReachedCustomer => (
        AmansiIcons.done,
        AmansiColors.success,
        l10n.notificationOrderReachedCustomerTitle,
        l10n.notificationOrderReachedCustomerMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.riderLeft => (
        AmansiIcons.warning,
        AmansiColors.danger,
        l10n.notificationRiderLeftTitle,
        l10n.notificationRiderLeftMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.riderNotFound => (
        AmansiIcons.warning,
        AmansiColors.danger,
        l10n.notificationRiderNotFoundTitle,
        l10n.notificationRiderNotFoundMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.orderUnanswered => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderUnansweredTitle,
        l10n.notificationOrderUnansweredMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.newTableOrder => (
        AmansiIcons.table,
        AmansiColors.primary,
        l10n.notificationNewTableOrderTitle(tableNumber),
        l10n.notificationNewOrderMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.tableOrderCancelled => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationTableOrderCancelledTitle(tableNumber),
        l10n.notificationOrderCancelledByCustomerMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.tableOrderUnanswered => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationTableOrderUnansweredTitle(tableNumber),
        l10n.notificationOrderUnansweredMessage(params['orderReference'] ?? ''),
      ),
      NotificationType.tableCashAsked => (
        AmansiIcons.wallet,
        AmansiColors.accent,
        l10n.notificationTableCashAskedTitle(tableNumber),
        l10n.notificationTableCashAskedMessage,
      ),
      NotificationType.tableBillPaid => (
        AmansiIcons.card,
        AmansiColors.success,
        l10n.notificationTableBillPaidTitle(tableNumber),
        l10n.notificationTableBillPaidMessage,
      ),
      NotificationType.tableJoinAsked => (
        AmansiIcons.personAdd,
        AmansiColors.primary,
        l10n.notificationTableJoinAskedTitle(tableNumber),
        l10n.notificationTableJoinAskedMessage,
      ),
      NotificationType.tableWaiterCalled => (
        AmansiIcons.table,
        AmansiColors.accent,
        l10n.notificationTableWaiterCalledTitle(tableNumber),
        TableOrderStrings.of(context).callReason(TableCallReason.parse(params['reason'] ?? '')),
      ),
      NotificationType.partyRequested => (
        AmansiIcons.celebration,
        AmansiColors.primary,
        l10n.notificationPartyRequestedTitle,
        l10n.notificationPartyRequestedMessage,
      ),
      NotificationType.partyStillWaiting => (
        AmansiIcons.waiting,
        AmansiColors.messageWarning,
        l10n.notificationPartyStillWaitingTitle,
        l10n.notificationPartyStillWaitingMessage,
      ),
      NotificationType.partyAccepted => (
        AmansiIcons.celebration,
        AmansiColors.success,
        l10n.notificationPartyAcceptedTitle,
        l10n.notificationPartyAcceptedMessage,
      ),
      NotificationType.partyCancelled => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationPartyCancelledTitle,
        l10n.notificationPartyCancelledMessage,
      ),
      NotificationType.bookingRequested => (
        AmansiIcons.calendar,
        AmansiColors.primary,
        l10n.notificationBookingRequestedTitle,
        l10n.notificationBookingRequestedMessage,
      ),
      NotificationType.bookingChanged => (
        AmansiIcons.calendar,
        AmansiColors.primary,
        l10n.notificationBookingChangedTitle,
        l10n.notificationBookingChangedMessage,
      ),
      NotificationType.bookingCancelled => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationBookingCancelledTitle,
        l10n.notificationBookingCancelledMessage,
      ),
      NotificationType.bookingStillWaiting => (
        AmansiIcons.waiting,
        AmansiColors.messageWarning,
        l10n.notificationBookingStillWaitingTitle,
        l10n.notificationBookingStillWaitingMessage,
      ),
      NotificationType.bookingConfirmed => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationBookingConfirmedTitle,
        l10n.notificationBookingWhen(moment('startsAt'), guests),
      ),
      NotificationType.bookingDaySummary => (
        AmansiIcons.calendar,
        AmansiColors.primary,
        l10n.notificationBookingDayTitle,
        l10n.notificationBookingDayMessage(int.tryParse(params['bookings'] ?? '') ?? 0, moment('startsAt')),
      ),
      NotificationType.bookingInOneHour => (
        AmansiIcons.waiting,
        AmansiColors.primary,
        l10n.notificationBookingSoonTitle,
        l10n.notificationBookingWhen(moment('startsAt'), guests),
      ),
      NotificationType.bookingAttendanceDue => (
        AmansiIcons.calendar,
        AmansiColors.messageWarning,
        l10n.notificationBookingAttendanceTitle,
        l10n.notificationBookingWhen(moment('startsAt'), guests),
      ),
      NotificationType.reviewReceived => (
        AmansiIcons.star,
        AmansiColors.success,
        l10n.notificationReviewReceivedTitle,
        l10n.notificationReviewReceivedMessage(params['rating'] ?? ''),
      ),
      NotificationType.subscriptionDueSoon => (
        AmansiIcons.wallet,
        AmansiColors.primary,
        l10n.notificationSubscriptionDueSoonTitle,
        l10n.notificationSubscriptionDueSoonMessage(moment('dueAt')),
      ),
      NotificationType.subscriptionOverdue => (
        AmansiIcons.warning,
        AmansiColors.danger,
        l10n.notificationSubscriptionOverdueTitle,
        l10n.notificationSubscriptionOverdueMessage(moment('suspendedAt')),
      ),
      NotificationType.subscriptionLapsed => (
        AmansiIcons.warning,
        AmansiColors.danger,
        l10n.notificationSubscriptionLapsedTitle,
        l10n.notificationSubscriptionLapsedMessage,
      ),
      NotificationType.subscriptionPaid => (
        AmansiIcons.wallet,
        AmansiColors.success,
        l10n.notificationSubscriptionPaidTitle,
        l10n.notificationSubscriptionPaidMessage(int.tryParse(params['months'] ?? '') ?? 1),
      ),
      NotificationType.businessApproved => (
        AmansiIcons.storefront,
        AmansiColors.success,
        l10n.notificationBusinessApprovedTitle,
        l10n.notificationBusinessApprovedMessage,
      ),
      NotificationType.businessRejected => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationBusinessRejectedTitle,
        l10n.notificationBusinessRejectedMessage,
      ),
      NotificationType.businessSuspended => (
        AmansiIcons.blocked,
        AmansiColors.danger,
        l10n.notificationBusinessSuspendedTitle,
        l10n.notificationBusinessSuspendedMessage,
      ),
      NotificationType.businessReactivated => (
        AmansiIcons.storefront,
        AmansiColors.success,
        l10n.notificationBusinessReactivatedTitle,
        l10n.notificationBusinessReactivatedMessage,
      ),
      NotificationType.businessDeactivated => (
        AmansiIcons.blocked,
        AmansiColors.danger,
        l10n.notificationBusinessDeactivatedTitle,
        l10n.notificationBusinessDeactivatedMessage,
      ),
      NotificationType.offerApproved => (
        AmansiIcons.done,
        AmansiColors.success,
        l10n.notificationOfferApprovedTitle,
        l10n.notificationOfferApprovedMessage(params['offerName'] ?? ''),
      ),
      NotificationType.offerRejected => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOfferRejectedTitle,
        l10n.notificationOfferRejectedMessage(params['offerName'] ?? ''),
      ),
      NotificationType.offerPaused => (
        AmansiIcons.paused,
        AmansiColors.danger,
        l10n.notificationOfferPausedTitle,
        l10n.notificationOfferPausedMessage(params['offerName'] ?? ''),
      ),
      null => (AmansiIcons.notifications, AmansiColors.primary, l10n.notificationUnknownTitle, ''),
    };
    return NotificationContent(icon: icon, color: color, title: title, body: body, table: moment('startsAt'));
  }

  final String? table;
}
