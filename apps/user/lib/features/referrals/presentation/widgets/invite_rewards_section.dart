import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/referral_rewards_provider.dart';
import 'referral_reward_tile.dart';

class InviteRewardsSection extends ConsumerWidget {
  const InviteRewardsSection({super.key});

  static const emptyKey = Key('invite_rewards_empty');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rewards = ref.watch(referralRewardsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.inviteRewardsTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
        ),
        const SizedBox(height: AmansiSpacing.s),
        rewards.when(
          loading: () => const ShimmerCard(),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(referralRewardsProvider)),
          data: (items) => items.isEmpty
              ? Text(
                  l10n.inviteRewardsEmpty,
                  key: emptyKey,
                  style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                )
              : Column(
                  children: [
                    for (final reward in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
                        child: ReferralRewardTile(reward: reward),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
