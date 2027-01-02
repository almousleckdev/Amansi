import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_push/amansi_push.dart';
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/notification_dto.dart';
import '../data/notification_type.dart';

class NotificationContent extends InboxNotice {
  const NotificationContent({required super.icon, required super.color, required super.title, required super.body});

  factory NotificationContent.of(BuildContext context, NotificationDto notification, DateTime now) {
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
      NotificationType.tableOrderAccepted => (
        AmansiIcons.restaurant,
        AmansiColors.success,
        l10n.notificationOrderAcceptedTitle,
        l10n.notificationOrderAcceptedBody(restaurant, reference),
      ),
      NotificationType.tableOrderServed => (
        AmansiIcons.table,
        AmansiColors.success,
        l10n.notificationTableServedTitle,
        l10n.notificationTableServedBody(restaurant),
      ),
      NotificationType.tableJoinAsked => (
        AmansiIcons.personAdd,
        AmansiColors.primary,
        l10n.notificationTableJoinAskedTitle,
        l10n.notificationTableJoinAskedBody,
      ),
      NotificationType.tableJoinAccepted => (
        AmansiIcons.table,
        AmansiColors.success,
        l10n.notificationTableJoinAcceptedTitle,
        l10n.notificationTableJoinAcceptedBody(restaurant),
      ),
      NotificationType.tableJoinRefused => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationTableJoinRefusedTitle,
        l10n.notificationTableJoinRefusedBody(restaurant),
      ),
      NotificationType.tableWaiterComing => (
        AmansiIcons.table,
        AmansiColors.primary,
        l10n.notificationTableWaiterComingTitle,
        l10n.notificationTableWaiterComingBody(restaurant),
      ),
      NotificationType.tableOrderRefused => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderRejectedTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.tableOrderNoAnswer => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderNoAnswerTitle,
        l10n.notificationOrderNoAnswerBody(restaurant, reference),
      ),
      NotificationType.bookingAccepted => (
        AmansiIcons.calendar,
        AmansiColors.success,
        l10n.notificationBookingAcceptedTitle,
        l10n.notificationBookingBody(
          restaurant,
          amansiMomentLabel(context, DateTime.parse(params['startsAt'] ?? ''), now),
        ),
      ),
      NotificationType.bookingTomorrow => (
        AmansiIcons.calendar,
        AmansiColors.primary,
        l10n.notificationBookingTomorrowTitle,
        l10n.notificationBookingBody(
          restaurant,
          amansiMomentLabel(context, DateTime.parse(params['startsAt'] ?? ''), now),
        ),
      ),
      NotificationType.bookingTableChanged => (
        AmansiIcons.table,
        AmansiColors.primary,
        l10n.bookingTableChangedTitle,
        l10n.notificationTableChangedBody(restaurant, params['tables'] ?? ''),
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
      NotificationType.bookingUnanswered => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationBookingUnansweredTitle,
        l10n.notificationBookingUnansweredBody(restaurant),
      ),
      NotificationType.tableOpened => (
        AmansiIcons.table,
        AmansiColors.success,
        l10n.notificationTableOpenedTitle,
        l10n.notificationTableOpenedBody(
          restaurant,
          amansiMomentLabel(context, DateTime.parse(params['startsAt'] ?? ''), now),
        ),
      ),
      NotificationType.partyProposed => (
        AmansiIcons.celebration,
        AmansiColors.success,
        l10n.notificationPartyProposedTitle,
        l10n.notificationPartyProposedBody(restaurant),
      ),
      NotificationType.partyDeclined => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationPartyDeclinedTitle,
        l10n.notificationReasonBody(restaurant, params['reason'] ?? ''),
      ),
      NotificationType.partyUnanswered => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationPartyUnansweredTitle,
        l10n.notificationPartyUnansweredBody(restaurant),
      ),
      NotificationType.visitReviewAsked => (
        AmansiIcons.review,
        AmansiColors.primary,
        l10n.notificationVisitReviewTitle,
        l10n.notificationVisitReviewBody(restaurant),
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
      NotificationType.loyaltyGiftWon => (
        AmansiIcons.gift,
        AmansiColors.success,
        l10n.notificationLoyaltyGiftWonTitle,
        l10n.notificationLoyaltyGiftWonBody(params['dishName'] ?? '', restaurant),
      ),
      NotificationType.loyaltyGiftEndsSoon => (
        AmansiIcons.gift,
        AmansiColors.primary,
        l10n.notificationLoyaltyGiftEndsTitle,
        l10n.notificationLoyaltyGiftEndsBody(params['dishName'] ?? '', restaurant),
      ),
      NotificationType.promotionNearby => (
        AmansiIcons.offer,
        AmansiColors.primary,
        l10n.notificationPromotionNearbyTitle,
        l10n.notificationPromotionNearbyBody(restaurant, params['promotionName'] ?? ''),
      ),
      NotificationType.restaurantOpenedNearby => (
        AmansiIcons.storefront,
        AmansiColors.primary,
        l10n.notificationRestaurantOpenedTitle,
        l10n.notificationRestaurantOpenedBody(restaurant),
      ),
      NotificationType.orderCancelledNoAnswer => (
        AmansiIcons.cancelled,
        AmansiColors.danger,
        l10n.notificationOrderNoAnswerTitle,
        l10n.notificationOrderNoAnswerBody(restaurant, reference),
      ),
      NotificationType.riderChanged => (
        AmansiIcons.rider,
        AmansiColors.primary,
        l10n.notificationRiderChangedTitle,
        l10n.notificationRiderChangedBody(reference),
      ),
      NotificationType.accountBlocked => (
        AmansiIcons.blocked,
        AmansiColors.danger,
        l10n.notificationAccountBlockedTitle,
        params['reason'] ?? '',
      ),
      NotificationType.accountUnblocked => (
        AmansiIcons.check,
        AmansiColors.success,
        l10n.notificationAccountUnblockedTitle,
        l10n.notificationAccountUnblockedBody,
      ),
      null => (AmansiIcons.notifications, AmansiColors.primary, l10n.notificationUnknownTitle, ''),
    };
    return NotificationContent(icon: icon, color: color, title: title, body: body);
  }

  static String _refundedAmount(BuildContext context, Map<String, String> params) {
    final minorUnits = int.tryParse(params['amountMinorUnits'] ?? '');
    final currency = params['currency'];
    if (minorUnits == null || currency == null) return '';
    return MoneyDto(
      amountMinorUnits: minorUnits,
      currency: currency,
    ).format(Localizations.localeOf(context).languageCode);
  }
}
