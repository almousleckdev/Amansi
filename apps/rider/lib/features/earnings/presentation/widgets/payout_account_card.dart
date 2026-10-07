import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/payout_account_dto.dart';

class PayoutAccountCard extends StatelessWidget {
  const PayoutAccountCard({super.key, required this.account, required this.onEdit});

  static const _stripe = Color(0xFF635BFF);

  final PayoutAccountDto? account;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = account;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AmansiIconBadge(icon: AmansiIcons.card, size: 52, color: _stripe),
              const SizedBox(width: AmansiSpacing.m),
              const Expanded(
                child: Text(
                  'Stripe',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                ),
              ),
              if (current != null) AmansiStatusPill(label: l10n.connectedStatus, tone: AmansiStatusTone.positive),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          if (current == null)
            Text(l10n.noPayoutAccount, style: const TextStyle(color: AmansiColors.textMuted))
          else ...[
            Text(l10n.accountLabel, style: const TextStyle(color: AmansiColors.textMuted)),
            Text(
              current.accountReference,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
            ),
          ],
          const SizedBox(height: AmansiSpacing.m),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AmansiTextButton(
              label: current == null ? l10n.addPayoutAccountAction : l10n.editAction,
              onPressed: onEdit,
            ),
          ),
        ],
      ),
    );
  }
}
