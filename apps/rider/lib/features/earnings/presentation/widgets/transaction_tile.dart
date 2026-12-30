import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/transaction_dto.dart';
import '../../data/transaction_kind.dart';
import '../../data/withdrawal_status.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  final TransactionDto transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final credit = transaction.isCredit;
    final moment = transaction.occurredAt.toLocal();
    final when = '${DateFormat.yMMMd(localeName).format(moment)} • ${DateFormat.Hm(localeName).format(moment)}';
    final title = switch (transaction.kind) {
      TransactionKind.earning => l10n.transactionDelivery(transaction.reference),
      TransactionKind.tip => l10n.transactionTip(transaction.reference),
      TransactionKind.withdrawal => l10n.transactionWithdrawal,
    };
    final status = transaction.withdrawalStatus;
    return AmansiAmountTile(
      icon: switch (transaction.kind) {
        TransactionKind.earning => AmansiIcons.deliveries,
        TransactionKind.tip => AmansiIcons.favoriteFilled,
        TransactionKind.withdrawal => AmansiIcons.wallet,
      },
      title: title,
      details: [when],
      amount: transaction.amount.formatSigned(localeName, credit: credit),
      amountColor: credit ? AmansiColors.success : AmansiColors.textPrimary,
      status: switch (status) {
        WithdrawalStatus.requested => l10n.withdrawalRequested,
        WithdrawalStatus.paid => l10n.withdrawalPaid,
        WithdrawalStatus.rejected => l10n.withdrawalRejected,
        null => null,
      },
      statusColor: status == WithdrawalStatus.rejected ? AmansiColors.danger : AmansiColors.textMuted,
    );
  }
}
