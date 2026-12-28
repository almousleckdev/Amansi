import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/invitation_overview_dto.dart';
import '../actions/invitation_downloader.dart';
import '../actions/invitation_sharer.dart';
import '../providers/invitation_overview_controller.dart';
import 'invitation_countdown.dart';
import 'invitation_qr_card.dart';
import 'invitation_slots.dart';
import 'invite_locked_view.dart';
import 'invite_waiting_view.dart';
import 'reward_summary_card.dart';

class InvitationSection extends ConsumerStatefulWidget {
  const InvitationSection({super.key, required this.overview});

  static const generateKey = Key('invite_generate');
  static const shareKey = Key('invite_share');
  static const downloadKey = Key('invite_download');

  final InvitationOverviewDto overview;

  @override
  ConsumerState<InvitationSection> createState() => _InvitationSectionState();
}

class _InvitationSectionState extends ConsumerState<InvitationSection> {
  final GlobalKey _cardKey = GlobalKey();
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      await ref.read(invitationOverviewProvider.notifier).create();
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
      await ref.read(invitationOverviewProvider.notifier).refresh();
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final overview = widget.overview;
    if (!overview.unlocked) return const InviteLockedView();
    final invitation = overview.invitation;
    if (invitation != null) {
      return Column(
        children: [
          InvitationQrCard(
            link: invitation.link,
            repaintKey: _cardKey,
            footer: InvitationCountdown(
              expiresAt: invitation.expiresAt,
              onExpired: () => ref.read(invitationOverviewProvider.notifier).refresh(),
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          InvitationSlots(invitation: invitation),
          const SizedBox(height: AmansiSpacing.m),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              key: InvitationSection.shareKey,
              label: l10n.inviteShareAction,
              onPressed: () => shareInvitation(context, ref, _cardKey, invitation),
            ),
          ),
          const SizedBox(height: AmansiSpacing.s),
          SizedBox(
            width: double.infinity,
            child: AmansiButton(
              key: InvitationSection.downloadKey,
              label: l10n.inviteDownloadAction,
              secondary: true,
              onPressed: () => downloadInvitation(context, ref, _cardKey),
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          RewardSummaryCard(inviterReward: overview.inviterReward, inviteeReward: overview.inviteeReward),
        ],
      );
    }
    final next = overview.nextInvitationAt;
    if (next != null) {
      return Column(
        children: [
          InviteWaitingView(nextInvitationAt: next),
          const SizedBox(height: AmansiSpacing.m),
          RewardSummaryCard(inviterReward: overview.inviterReward, inviteeReward: overview.inviteeReward),
        ],
      );
    }
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AmansiSpacing.l),
          decoration: BoxDecoration(
            color: AmansiColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AmansiColors.shimmerBase),
          ),
          child: Column(
            children: [
              const AmansiIcon(AmansiIcons.personAdd, size: 44, color: AmansiColors.invitationRed),
              const SizedBox(height: AmansiSpacing.m),
              Text(l10n.inviteGenerateMessage, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
              const SizedBox(height: AmansiSpacing.m),
              SizedBox(
                width: double.infinity,
                child: AmansiButton(
                  key: InvitationSection.generateKey,
                  label: l10n.inviteGenerateAction,
                  loading: _generating,
                  onPressed: _generate,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AmansiSpacing.m),
        RewardSummaryCard(inviterReward: overview.inviterReward, inviteeReward: overview.inviteeReward),
      ],
    );
  }
}
