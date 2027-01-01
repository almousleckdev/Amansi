import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/reward_description.dart';
import '../../data/referral_reward_dto.dart';
import '../../../promotions/data/personal_coupon_state.dart';

class ReferralRewardTile extends StatelessWidget {
  const ReferralRewardTile({super.key, required this.reward});

  static const copyKey = Key('reward_copy_code');
  static const stateKey = Key('reward_state');

  final ReferralRewardDto reward;

  (String, Color) _state(AppLocalizations l10n) => switch (reward.state) {
    PersonalCouponState.available => (l10n.rewardAvailable, AmansiColors.success),
    PersonalCouponState.used => (l10n.rewardUsed, AmansiColors.textMuted),
    PersonalCouponState.expired => (l10n.rewardExpired, AmansiColors.danger),
  };

  Future<void> _copy(BuildContext context) async {
    final code = reward.code;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (context.mounted) {
      showAmansiMessage(context, AppLocalizations.of(context).rewardCodeCopied, tone: AmansiMessageTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final (stateLabel, stateColor) = _state(l10n);
    final until = reward.validUntil;
    final code = reward.code;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  reward.earnedAsInviter ? l10n.rewardAsInviter : l10n.rewardAsInvitee,
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
              ),
              Text(
                stateLabel,
                key: stateKey,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: stateColor),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            RewardDescription.of(
              l10n,
              locale,
              percentage: reward.isPercentage,
              value: reward.value,
              maxDiscount: reward.maxDiscountMinorUnits,
              minimumOrder: reward.minimumOrderMinorUnits,
            ),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          if (until != null)
            Text(
              l10n.rewardValidUntil(DateFormat.yMMMd(locale).format(until.toLocal())),
              style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
            ),
          if (code != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs + 2),
                  decoration: BoxDecoration(color: AmansiColors.surfaceMuted, borderRadius: BorderRadius.circular(10)),
                  child: Text(
                    code,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 1.4),
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                AmansiTextButton(key: copyKey, label: l10n.rewardCopyCode, onPressed: () => _copy(context)),
              ],
            ),
            if (reward.state == PersonalCouponState.available)
              Padding(
                padding: const EdgeInsets.only(top: AmansiSpacing.xs),
                child: Text(
                  l10n.rewardUseAtCheckout,
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
