import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/invitation_dto.dart';

class InvitationSlots extends StatelessWidget {
  const InvitationSlots({super.key, required this.invitation});

  static const usedKey = Key('invitation_slots_used');
  static const remainingKey = Key('invitation_slots_remaining');

  final InvitationDto invitation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var slot = 0; slot < invitation.maxReferrals; slot++)
              Container(
                width: 18,
                height: 18,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: slot < invitation.usedSlots ? AmansiColors.success : AmansiColors.shimmerBase,
                ),
              ),
          ],
        ),
        const SizedBox(height: AmansiSpacing.s),
        Text(
          l10n.inviteSlotsUsed(invitation.usedSlots, invitation.maxReferrals),
          key: usedKey,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        Text(
          l10n.inviteSlotsRemaining(invitation.remainingSlots),
          key: remainingKey,
          style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
        ),
      ],
    );
  }
}
