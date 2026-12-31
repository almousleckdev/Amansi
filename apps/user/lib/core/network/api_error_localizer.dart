import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import '../../l10n/generated/app_localizations.dart';

String localizeApiError(BuildContext context, ApiException exception, {String? invalidCredentialsMessage}) {
  final l10n = AppLocalizations.of(context);
  final ownMessage = switch (exception.kind) {
    ApiErrorKind.accountBlocked => l10n.accountBlocked,
    ApiErrorKind.accountDeleted => l10n.accountDeleted,
    ApiErrorKind.validation ||
    ApiErrorKind.domainRuleViolated ||
    ApiErrorKind.conflict => _messageForCode(l10n, exception.code),
    _ => null,
  };
  return ownMessage ??
      ApiErrorStrings.of(context).describe(exception, invalidCredentialsMessage: invalidCredentialsMessage);
}

String? _messageForCode(AppLocalizations l10n, String? code) => switch (code) {
  'GOOGLE_SIGN_IN_FAILED' => l10n.googleSignInFailed,
  'APPLE_SIGN_IN_FAILED' => l10n.appleSignInFailed,
  'SOCIAL_ACCOUNT_ALREADY_LINKED' => l10n.errorSocialAccountAlreadyLinked,
  'PHONE_ALREADY_USED' => l10n.errorPhoneAlreadyUsed,
  'REQUEST_ALREADY_USED' => l10n.errorOrderAlreadyPlaced,
  'ORDER_ALREADY_PICKED_UP' => l10n.errorOrderAlreadyPickedUp,
  'ORDER_DETAILS_LOCKED' => l10n.errorOrderDetailsLocked,
  'ORDER_NOT_BEING_PREPARED' => l10n.errorOrderNotBeingPrepared,
  'ALREADY_REVIEWED' => l10n.reviewAlready,
  'ORDER_NOT_REVIEWABLE' => l10n.reviewNotAvailable,
  'ORDER_NOT_REMOVABLE' => l10n.errorOrderNotRemovable,
  'WISHLIST_FULL' => l10n.errorWishlistFull,
  'ACCOUNT_DELETION_BLOCKED_ACTIVE_ORDERS' => l10n.deleteAccountBlockedActiveOrders,
  'ACCOUNT_DELETION_BLOCKED_OPEN_BOOKINGS' => l10n.deleteAccountBlockedOpenBookings,
  'TIP_ORDER_NOT_DELIVERED' => l10n.errorTipOrderNotDelivered,
  'TIP_NO_RIDER' => l10n.errorTipNoRider,
  'TIP_WINDOW_CLOSED' => l10n.errorTipWindowClosed,
  'TIP_ALREADY_GIVEN' => l10n.errorTipAlreadyGiven,
  'TIP_AMOUNT_INVALID' => l10n.errorTipAmountInvalid,
  'PASSWORD_CONFIRMATION_FAILED' => l10n.errorPasswordConfirmationFailed,
  'REFERRAL_NOT_UNLOCKED' => l10n.errorReferralNotUnlocked,
  'REFERRAL_COOLDOWN' => l10n.errorReferralCooldown,
  'REFERRAL_INVALID_CODE' => l10n.errorReferralInvalidCode,
  'REFERRAL_EXPIRED' => l10n.errorReferralExpired,
  'REFERRAL_REVOKED' => l10n.errorReferralRevoked,
  'REFERRAL_FULL' => l10n.errorReferralFull,
  'REFERRAL_ALREADY_REFERRED' => l10n.errorReferralAlreadyReferred,
  'REFERRAL_OWN_INVITATION' => l10n.errorReferralOwnInvitation,
  'REFERRAL_NOT_NEW_CUSTOMER' => l10n.errorReferralNotNewCustomer,
  'REFERRAL_INVITER_UNAVAILABLE' => l10n.errorReferralInviterUnavailable,
  _ => null,
};
