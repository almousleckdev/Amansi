import 'package:flutter/widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import 'api_error_kind.dart';
import 'api_exception.dart';

String localizeApiError(BuildContext context, ApiException exception, {String? invalidCredentialsMessage}) {
  final l10n = AppLocalizations.of(context);
  switch (exception.kind) {
    case ApiErrorKind.accountNotFound:
      return invalidCredentialsMessage ?? l10n.errorGeneric;

    case ApiErrorKind.invalidCredentials:
      return invalidCredentialsMessage ?? exception.detail ?? l10n.errorGeneric;
    case ApiErrorKind.accountBlocked:
      return l10n.accountBlocked;
    case ApiErrorKind.accountDeleted:
      return l10n.accountDeleted;
    case ApiErrorKind.rateLimited:
      return l10n.rateLimited;
    case ApiErrorKind.network:
      return l10n.networkError;
    case ApiErrorKind.expired:
      return l10n.otpExpired;
    case ApiErrorKind.validation:
    case ApiErrorKind.domainRuleViolated:
      return switch (exception.code) {
        'GOOGLE_SIGN_IN_FAILED' => l10n.googleSignInFailed,
        'APPLE_SIGN_IN_FAILED' => l10n.appleSignInFailed,
        'SOCIAL_ACCOUNT_ALREADY_LINKED' => l10n.errorSocialAccountAlreadyLinked,
        'PHONE_ALREADY_USED' => l10n.errorPhoneAlreadyUsed,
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
        _ => exception.detail ?? l10n.errorGeneric,
      };
    case ApiErrorKind.passwordNotSet:
      return exception.detail ?? l10n.errorGeneric;
    case ApiErrorKind.sessionExpired:
      return l10n.sessionExpired;
    case ApiErrorKind.unknown:
      return l10n.errorGeneric;
  }
}
