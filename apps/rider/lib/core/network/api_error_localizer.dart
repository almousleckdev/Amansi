import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

String localizeApiError(BuildContext context, ApiException exception, {String? invalidCredentialsMessage}) {
  final l10n = AppLocalizations.of(context);
  final byCode = _messageForCode(l10n, exception.code);
  if (byCode != null) return byCode;
  return switch (exception.kind) {
    ApiErrorKind.accountRemoved => l10n.accountRemoved,
    ApiErrorKind.accountBlocked || ApiErrorKind.accountDeleted || ApiErrorKind.forbidden => l10n.errorForbidden,
    _ => ApiErrorStrings.of(context).describe(exception, invalidCredentialsMessage: invalidCredentialsMessage),
  };
}

String? _messageForCode(AppLocalizations l10n, String? code) => switch (code) {
  'PASSWORD_CONFIRMATION_FAILED' => l10n.errorPasswordConfirmationFailed,
  'DRIVER_UNDER_AGE' => l10n.errorDriverUnderAge,
  'DRIVER_NATIONAL_ID_TAKEN' => l10n.errorNationalIdTaken,
  'DRIVER_PLATE_TAKEN' => l10n.errorPlateTaken,
  'DRIVER_NOT_APPROVED' => l10n.errorDriverNotApproved,
  'DRIVER_ON_DELIVERY' => l10n.errorDriverOnDelivery,
  'DRIVER_NOT_AVAILABLE' => l10n.errorDriverNotAvailable,
  'OFFER_NO_LONGER_AVAILABLE' => l10n.errorOfferUnavailable,
  'DELIVERY_STATE_CONFLICT' => l10n.errorDeliveryStateConflict,
  'WRONG_DELIVERY_CODE' => l10n.errorWrongDeliveryCode,
  'DELIVERY_CODE_LOCKED' => l10n.errorDeliveryCodeLocked,
  'NOT_AT_PICKUP' => l10n.errorNotAtPickup,
  'NOT_AT_DROPOFF' => l10n.errorNotAtDropoff,
  'LOCATION_UNAVAILABLE' => l10n.errorLocationUnavailable,
  'DELIVERY_NOT_RELEASABLE' => l10n.errorDeliveryNotReleasable,
  'WITHDRAWAL_BELOW_MINIMUM' => l10n.errorWithdrawalBelowMinimum,
  'INSUFFICIENT_BALANCE' => l10n.errorInsufficientBalance,
  'REQUEST_ALREADY_USED' => l10n.errorRequestAlreadyUsed,
  'PAYOUT_ACCOUNT_RECENTLY_CHANGED' => l10n.errorPayoutAccountRecentlyChanged,
  'PAYOUT_ACCOUNT_REQUIRED' => l10n.errorPayoutAccountRequired,
  'ACCOUNT_DELETION_BLOCKED_ACTIVE_DELIVERY' => l10n.errorDeleteBlockedActiveDelivery,
  'ACCOUNT_DELETION_BLOCKED_UNPAID_EARNINGS' => l10n.errorDeleteBlockedUnpaidEarnings,
  _ => null,
};
