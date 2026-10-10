import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/reward_description.dart';
import '../../data/attach_result_dto.dart';

class AttachResultContent extends StatelessWidget {
  const AttachResultContent({super.key, required this.result, required this.onDone});

  static const doneKey = Key('attach_done');

  final AttachResultDto result;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final reward = result.inviteeReward;
    final inviter = result.inviterFirstName;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AmansiIcon(AmansiIcons.done, size: 44, color: AmansiColors.success),
        const SizedBox(height: AmansiSpacing.m),
        Text(
          l10n.attachSuccessTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        if (inviter != null) ...[
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.attachSuccessFrom(inviter),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AmansiColors.textMuted),
          ),
        ],
        const SizedBox(height: AmansiSpacing.s),
        Text(
          reward == null
              ? l10n.attachSuccessNoReward
              : l10n.attachSuccessReward(
                  RewardDescription.of(
                    l10n,
                    locale,
                    percentage: reward.isPercentage,
                    value: reward.value,
                    maxDiscount: reward.maxDiscountMinorUnits,
                    minimumOrder: reward.minimumOrderMinorUnits,
                    validDays: reward.validDays,
                  ),
                ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13),
        ),
        const SizedBox(height: AmansiSpacing.m),
        SizedBox(
          width: double.infinity,
          child: AmansiButton(key: doneKey, label: l10n.attachDoneAction, onPressed: onDone),
        ),
      ],
    );
  }
}
