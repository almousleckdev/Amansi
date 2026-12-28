import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/notification_dto.dart';
import '../../data/notification_type.dart';
import '../notification_time.dart';

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.now});

  static const _badgeSize = 44.0;

  final NotificationDto notification;
  final DateTime now;

  static String _refundedAmount(BuildContext context, Map<String, String> params) {
    final minorUnits = int.tryParse(params['amountMinorUnits'] ?? '');
    final currency = params['currency'];
    if (minorUnits == null || currency == null) return '';
    return MoneyDto(
      amountMinorUnits: minorUnits,
      currency: currency,
    ).format(Localizations.localeOf(context).languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final params = notification.params;
    final reference = params['orderReference'] ?? '';
    final restaurant = params['businessName'] ?? '';
    final (icon, color, title, body) = switch (notification.type) {
      NotificationType.orderAccepted => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationOrderAcceptedTitle,
        l10n.notificationOrderAcceptedBody(restaurant, reference),
      ),
      NotificationType.orderRejected => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderRejectedTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.orderPreparing => (
        AmansiIcons.restaurant,
        AmansiColors.primary,
        l10n.notificationOrderPreparingTitle,
        l10n.notificationOrderPreparingBody(restaurant, reference),
      ),
      NotificationType.orderReady => (
        AmansiIcons.deliveries,
        AmansiColors.primary,
        l10n.notificationOrderReadyTitle,
        l10n.notificationOrderReadyBody(reference),
      ),
      NotificationType.riderAssigned => (
        AmansiIcons.rider,
        AmansiColors.primary,
        l10n.notificationRiderAssignedTitle,
        l10n.notificationRiderAssignedBody(reference),
      ),
      NotificationType.riderAtRestaurant => (
        AmansiIcons.place,
        AmansiColors.primary,
        l10n.notificationRiderAtRestaurantTitle,
        l10n.notificationRiderAtRestaurantBody(reference),
      ),
      NotificationType.orderPickedUp => (
        AmansiIcons.deliveries,
        AmansiColors.primary,
        l10n.notificationOrderPickedUpTitle,
        l10n.notificationOrderPickedUpBody(reference),
      ),
      NotificationType.riderArrived => (
        AmansiIcons.place,
        AmansiColors.success,
        l10n.notificationRiderArrivedTitle,
        l10n.notificationRiderArrivedBody(reference),
      ),
      NotificationType.orderRefunded => (
        AmansiIcons.wallet,
        AmansiColors.success,
        l10n.notificationOrderRefundedTitle,
        l10n.notificationOrderRefundedBody(_refundedAmount(context, params)),
      ),
      NotificationType.orderDelivered => (
        AmansiIcons.done,
        AmansiColors.success,
        l10n.notificationOrderDeliveredTitle,
        l10n.notificationOrderDeliveredBody(reference),
      ),
      NotificationType.orderCancelledByRestaurant => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderCancelledTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.bookingAccepted => (
        AmansiIcons.calendar,
        AmansiColors.success,
        l10n.notificationBookingAcceptedTitle,
        l10n.notificationBookingBody(
          restaurant,
          describeNotificationTime(context, DateTime.parse(params['startsAt'] ?? ''), now),
        ),
      ),
      NotificationType.bookingDeclined => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationBookingDeclinedTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.bookingCancelledByRestaurant => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationBookingCancelledTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.reviewReply => (
        AmansiIcons.review,
        AmansiColors.primary,
        l10n.notificationReviewReplyTitle,
        l10n.notificationReviewReplyBody,
      ),
      NotificationType.referralUnlocked => (
        AmansiIcons.personAdd,
        AmansiColors.invitationRed,
        l10n.notificationReferralUnlockedTitle,
        l10n.notificationReferralUnlockedBody,
      ),
      NotificationType.referralJoined => (
        AmansiIcons.personAdd,
        AmansiColors.success,
        l10n.notificationReferralJoinedTitle,
        l10n.notificationReferralJoinedBody,
      ),
      NotificationType.referralRewarded => (
        AmansiIcons.gift,
        AmansiColors.success,
        l10n.notificationReferralRewardedTitle,
        l10n.notificationReferralRewardedBody,
      ),
      null => (AmansiIcons.notifications, AmansiColors.primary, l10n.notificationUnknownTitle, ''),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + 2),
      child: Row(
        children: [
          Container(
            width: _badgeSize,
            height: _badgeSize,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: AmansiIcon(icon, color: AmansiColors.surface, size: 22),
          ),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
                ),
                if (body.isNotEmpty) Text(body, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
                Text(
                  describeNotificationTime(context, notification.createdAt, now),
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
              ],
            ),
          ),
          if (!notification.read)
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.primary),
            ),
        ],
      ),
    );
  }
}
