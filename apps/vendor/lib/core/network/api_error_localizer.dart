import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_sign_in/amansi_sign_in.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

String localizeApiError(
  BuildContext context,
  ApiException failure, {
  String? invalidCredentialsMessage,
  String? refusedMessage,
}) {
  final l10n = AppLocalizations.of(context);
  return switch (failure) {
    ApiException(kind: ApiErrorKind.passwordNotSet) => l10n.passwordNotSetMessage,
    ApiException(kind: ApiErrorKind.accountRemoved) => l10n.accountClosedMessage,
    ApiException(code: 'ACCOUNT_LOCKED') => l10n.accountClosedMessage,
    ApiException(code: 'PASSWORD_CONFIRMATION_FAILED') => SignInStrings.of(context).currentPasswordIncorrect,
    ApiException(code: 'BOOKING_SLOT_FULL') => l10n.bookingSlotFullMessage,
    ApiException(code: 'BOOKING_PASSED') => l10n.bookingPassedMessage,
    ApiException(code: 'REVIEW_HIDDEN') => l10n.reviewHiddenMessage,
    ApiException(code: 'ALREADY_REPORTED') => l10n.reviewAlreadyReportedMessage,
    ApiException(kind: ApiErrorKind.domainRuleViolated) when refusedMessage != null => refusedMessage,
    _ => ApiErrorStrings.of(context).describe(failure, invalidCredentialsMessage: invalidCredentialsMessage),
  };
}
