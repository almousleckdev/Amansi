import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'balance_row.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.available,
    required this.periodEarning,
    required this.pending,
    required this.onWithdraw,
  });

  final MoneyDto available;
  final MoneyDto? periodEarning;
  final MoneyDto pending;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final earned = periodEarning;
    final localeName = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 14, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.availableBalance, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        available.formatWithCode(localeName),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AmansiSpacing.m),
              AmansiButton(label: l10n.withdrawAction, compact: true, onPressed: onWithdraw),
            ],
          ),
          const AmansiDivider(spacing: AmansiSpacing.m),
          if (earned == null)
            const ShimmerLine(width: double.infinity)
          else
            BalanceRow(label: l10n.deliveryEarnings, amount: earned.formatWithCode(localeName)),
          const SizedBox(height: AmansiSpacing.s),
          BalanceRow(label: l10n.pendingBalance, amount: pending.formatWithCode(localeName)),
        ],
      ),
    );
  }
}
