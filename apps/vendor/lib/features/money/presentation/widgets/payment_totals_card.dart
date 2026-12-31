import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/payment_totals.dart';
import 'headline_amount.dart';
import '../../../../core/widgets/muted_note.dart';

class PaymentTotalsCard extends StatelessWidget {
  const PaymentTotalsCard({super.key, required this.totals});

  final PaymentTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeadlineAmount(label: l10n.collectedLabel, amount: totals.collected),
          const SizedBox(height: AmansiSpacing.s),
          AmansiFactRow(label: l10n.paymentsCountFact, value: '${totals.collectedCount}'),
          AmansiFactRow(label: l10n.refundedFact, value: totals.refunded.format(l10n.localeName)),
          if (totals.inProgress > 0) AmansiFactRow(label: l10n.refundInProgress, value: '${totals.inProgress}'),
          const SizedBox(height: AmansiSpacing.s),
          MutedNote(l10n.paymentsNote),
        ],
      ),
    );
  }
}
