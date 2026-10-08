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
        'ORDER_ALREADY_PICKED_UP' => l10n.errorOrderAlreadyPickedUp,
        'ORDER_DETAILS_LOCKED' => l10n.errorOrderDetailsLocked,
        'ORDER_NOT_BEING_PREPARED' => l10n.errorOrderNotBeingPrepared,
        'ALREADY_REVIEWED' => l10n.reviewAlready,
        'ORDER_NOT_REVIEWABLE' => l10n.reviewNotAvailable,
        'ORDER_NOT_REMOVABLE' => l10n.errorOrderNotRemovable,
        'WISHLIST_FULL' => l10n.errorWishlistFull,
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
