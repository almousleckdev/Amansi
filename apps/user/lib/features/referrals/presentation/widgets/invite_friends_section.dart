import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/referral_history_controller.dart';
import 'referral_history_tile.dart';

class InviteFriendsSection extends ConsumerWidget {
  const InviteFriendsSection({super.key});

  static const emptyKey = Key('invite_friends_empty');
  static const loadMoreKey = Key('invite_friends_load_more');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(referralHistoryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.inviteHistoryTitle,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
        ),
        const SizedBox(height: AmansiSpacing.s),
        history.when(
          loading: () => const ShimmerCard(),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(referralHistoryProvider)),
          data: (state) => state.items.isEmpty
              ? Text(
                  l10n.inviteHistoryEmpty,
                  key: emptyKey,
                  style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                )
              : Column(
                  children: [
                    for (final item in state.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
                        child: ReferralHistoryTile(item: item),
                      ),
                    if (state.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
                    if (state.hasMore && !state.loadingMore)
                      AmansiTextButton(
                        key: loadMoreKey,
                        label: l10n.loadMoreAction,
                        onPressed: () => ref.read(referralHistoryProvider.notifier).loadMore(),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
