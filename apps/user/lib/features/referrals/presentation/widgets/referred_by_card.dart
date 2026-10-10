import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/reward_description.dart';
import '../../data/referral_status.dart';
import '../../data/referred_by_dto.dart';

class ReferredByCard extends StatelessWidget {
  const ReferredByCard({super.key, required this.referredBy});

  static const cardKey = Key('referred_by_card');

  final ReferredByDto referredBy;

  String _message(AppLocalizations l10n, String locale) {
    if (referredBy.status == ReferralStatus.rewarded) return l10n.inviteReferredByRewarded;
    final reward = referredBy.inviteeReward;
    if (reward == null) return l10n.inviteReferredByPendingNoReward;
    return l10n.inviteReferredByPending(
      RewardDescription.of(
        l10n,
        locale,
        percentage: reward.isPercentage,
        value: reward.value,
        maxDiscount: reward.maxDiscountMinorUnits,
        minimumOrder: reward.minimumOrderMinorUnits,
        validDays: reward.validDays,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Container(
      key: cardKey,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AmansiIcon(AmansiIcons.gift, size: 28, color: AmansiColors.invitationRed),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.inviteReferredByTitle(referredBy.inviterFirstName ?? l10n.inviteFriendFallback),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AmansiSpacing.xs),
                Text(_message(l10n, locale), style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
