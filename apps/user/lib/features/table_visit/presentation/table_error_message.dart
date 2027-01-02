import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../../core/network/api_error_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../home/data/storefront_status.dart';

String tableErrorMessage(BuildContext context, ApiException failure) {
  final l10n = AppLocalizations.of(context);
  return switch (failure.code) {
    'TABLE_IN_USE' => l10n.tableInUseMessage,
    'TABLE_VISIT_ELSEWHERE' => l10n.tableVisitElsewhereMessage,
    'TABLE_JOIN_OVER' => l10n.tableJoinUnanswered,
    'TABLE_JOIN_REFUSED' => l10n.tableJoinClosedMessage,
    'TABLE_FULL' => l10n.tableFullMessage,
    'TABLE_PAYMENT_IN_PROGRESS' => l10n.tablePaymentInProgressMessage,
    'TABLE_CASH_DUE' => l10n.tablePayBeforeLeavingMessage,
    'TABLE_CALL_TOO_EARLY' => l10n.tableOrderBeforeCallingMessage,
    'TABLE_ALREADY_CALLED' || 'TABLE_WAITER_COMING' => l10n.tableAlreadyCalledMessage,
    'TABLE_ORDERING_OFF' => l10n.tableOrderWithWaiter,
    'TABLE_VISIT_CLOSED' => l10n.tableVisitClosedMessage,
    'TABLE_ORDER_ANSWERED' => l10n.tableOrderAnsweredMessage,
    'TABLE_TOO_MANY_WAITING' => l10n.tableTooManyWaitingMessage,
    'TABLE_ORDER_IN_PROGRESS' => l10n.tableStillServingMessage,
    'TABLE_NOTHING_DUE' => l10n.tableNothingDueMessage,
    'TOTAL_CHANGED' => l10n.tablePricesChangedMessage,
    _ => describeCannotOrderReason(l10n, failure.code) ?? localizeApiError(context, failure),
  };
}
