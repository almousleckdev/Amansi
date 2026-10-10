import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class InviteLockedView extends StatelessWidget {
  const InviteLockedView({super.key});

  static const lockedKey = Key('invite_locked');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: lockedKey,
      padding: const EdgeInsets.all(AmansiSpacing.l),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        children: [
          const AmansiIcon(AmansiIcons.personAdd, size: 44, color: AmansiColors.textMuted),
          const SizedBox(height: AmansiSpacing.m),
          Text(
            l10n.inviteLockedTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AmansiSpacing.xs),
          Text(
            l10n.inviteLockedMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
          ),
        ],
      ),
    );
  }
}
