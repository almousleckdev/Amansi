import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/transaction_dto.dart';
import '../../data/transaction_kind.dart';
import '../../data/withdrawal_status.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction});

  static const _badgeSize = 44.0;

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        children: [
          AmansiIconBadge(
            icon: switch (transaction.kind) {
              TransactionKind.earning => AmansiIcons.deliveries,
              TransactionKind.tip => AmansiIcons.favoriteFilled,
              TransactionKind.withdrawal => AmansiIcons.wallet,
            },
            size: _badgeSize,
          ),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                ),
                Text(when, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                transaction.amount.formatSigned(localeName, credit: credit),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: credit ? AmansiColors.success : AmansiColors.textPrimary,
                ),
              ),
              if (status != null)
                Text(
                  switch (status) {
                    WithdrawalStatus.requested => l10n.withdrawalRequested,
                    WithdrawalStatus.paid => l10n.withdrawalPaid,
                    WithdrawalStatus.rejected => l10n.withdrawalRejected,
                  },
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: status == WithdrawalStatus.rejected ? AmansiColors.danger : AmansiColors.textMuted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
