import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/money/money_dto.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'labeled_amount.dart';

class OfferEarningRow extends StatelessWidget {
  const OfferEarningRow({super.key, required this.deliveryFee, required this.totalEarning});

  final MoneyDto deliveryFee;
  final MoneyDto totalEarning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Row(
      children: [
        Expanded(
          child: LabeledAmount(
            label: l10n.deliveryFeeLabel,
            amount: deliveryFee.format(localeName),
            color: AmansiColors.primary,
            alignment: CrossAxisAlignment.start,
          ),
        ),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: LabeledAmount(
            label: l10n.totalEarningLabel,
            amount: totalEarning.format(localeName),
            color: AmansiColors.success,
            alignment: CrossAxisAlignment.end,
          ),
        ),
      ],
    );
  }
}
