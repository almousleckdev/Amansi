import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/invitation_overview_controller.dart';
import '../providers/referral_history_controller.dart';
import '../providers/referral_rewards_provider.dart';
import '../providers/referred_by_provider.dart';
import '../widgets/invitation_section.dart';
import '../widgets/invite_friends_section.dart';
import '../widgets/invite_rewards_section.dart';
import '../widgets/referred_by_card.dart';
import '../../../scan/presentation/screens/scan_code_screen.dart';

class InviteFriendsScreen extends ConsumerWidget {
  const InviteFriendsScreen({super.key});

  static const scanKey = Key('invite_scan');
  static const listKey = Key('invite_list');

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(referralRewardsProvider);
    ref.invalidate(referralHistoryProvider);
    ref.invalidate(referredByProvider);
    await ref.read(invitationOverviewProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final overview = ref.watch(invitationOverviewProvider);
    final referredBy = ref.watch(referredByProvider).valueOrNull;
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(
        title: l10n.inviteTitle,
        actions: [
          AmansiIconButton(
            key: scanKey,
            icon: AmansiIcons.add,
            tooltip: l10n.scanQrAction,
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ScanCodeScreen())),
          ),
        ],
      ),
      body: overview.when(
        loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
        error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(invitationOverviewProvider)),
        data: (data) => AmansiRefreshableList(
          key: listKey,
          onRefresh: () => _refresh(ref),
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            if (referredBy != null) ...[
              ReferredByCard(referredBy: referredBy),
              const SizedBox(height: AmansiSpacing.m),
            ],
            InvitationSection(overview: data),
            const SizedBox(height: AmansiSpacing.l),
            const InviteRewardsSection(),
            const SizedBox(height: AmansiSpacing.l),
            const InviteFriendsSection(),
          ],
        ),
      ),
    );
  }
}
