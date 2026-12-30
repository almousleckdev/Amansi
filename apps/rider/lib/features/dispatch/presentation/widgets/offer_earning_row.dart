import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'labeled_amount.dart';

class OfferEarningRow extends StatelessWidget {
  const OfferEarningRow({super.key, required this.deliveryFee, required this.totalEarning});

  static const _earningSize = 26.0;

  final MoneyDto deliveryFee;
  final MoneyDto totalEarning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 3,
          child: LabeledAmount(
            label: l10n.totalEarningLabel,
            amount: totalEarning.formatWithCode(localeName),
            color: AmansiColors.success,
            alignment: CrossAxisAlignment.start,
            amountSize: _earningSize,
          ),
        ),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          flex: 2,
          child: LabeledAmount(
            label: l10n.deliveryFeeLabel,
            amount: deliveryFee.formatWithCode(localeName),
            color: AmansiColors.primary,
            alignment: CrossAxisAlignment.end,
          ),
        ),
      ],
    );
  }
}
