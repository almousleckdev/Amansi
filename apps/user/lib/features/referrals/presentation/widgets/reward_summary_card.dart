import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/reward_description.dart';
import '../../data/reward_preview_dto.dart';

class RewardSummaryCard extends StatelessWidget {
  const RewardSummaryCard({super.key, required this.inviterReward, required this.inviteeReward});

  static const inviterKey = Key('reward_summary_inviter');
  static const inviteeKey = Key('reward_summary_invitee');

  final RewardPreviewDto? inviterReward;
  final RewardPreviewDto? inviteeReward;

  String _describe(AppLocalizations l10n, String locale, RewardPreviewDto reward) => RewardDescription.of(
    l10n,
    locale,
    percentage: reward.isPercentage,
    value: reward.value,
    maxDiscount: reward.maxDiscountMinorUnits,
    minimumOrder: reward.minimumOrderMinorUnits,
    validDays: reward.validDays,
  );

  @override
  Widget build(BuildContext context) {
    final inviter = inviterReward;
    final invitee = inviteeReward;
    if (inviter == null && invitee == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (inviter != null)
              Text(
                l10n.inviteYouEarn(_describe(l10n, locale, inviter)),
                key: inviterKey,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            if (inviter != null && invitee != null) const SizedBox(height: AmansiSpacing.xs),
            if (invitee != null)
              Text(
                l10n.inviteFriendEarns(_describe(l10n, locale, invitee)),
                key: inviteeKey,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: AmansiSpacing.xs),
            Text(l10n.inviteRewardWhen, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
