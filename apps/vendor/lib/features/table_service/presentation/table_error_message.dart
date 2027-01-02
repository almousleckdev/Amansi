import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';

import '../../../core/network/api_error_localizer.dart';
import '../../../l10n/generated/app_localizations.dart';

String tableErrorMessage(BuildContext context, ApiException failure) {
  final l10n = AppLocalizations.of(context);
  return switch (failure.code) {
    'TABLES_REQUIRED' => l10n.tablesRequiredMessage,
    'TABLE_IN_USE' => l10n.tableInUseMessage,
    'TABLE_ORDER_IN_PROGRESS' => l10n.tableOrderInProgressMessage,
    'TABLE_PAYMENT_IN_PROGRESS' => l10n.tablePaymentInProgressMessage,
    'TABLE_CASH_DUE' => l10n.tableCashDueMessage,
    'CASH_DUE_CHANGED' => l10n.cashDueChangedMessage,
    'CASH_ALREADY_COLLECTED' => l10n.cashAlreadyCollectedMessage,
    'TABLE_FULL' => l10n.tableFullMessage,
    'TABLE_JOIN_OVER' ||
    'TABLE_ORDER_ANSWERED' ||
    'TABLE_ORDER_CHANGED' ||
    'TABLE_NOTHING_DUE' ||
    'TABLE_VISIT_CLOSED' => l10n.tableChangedMessage,
    _ => localizeApiError(context, failure),
  };
}
