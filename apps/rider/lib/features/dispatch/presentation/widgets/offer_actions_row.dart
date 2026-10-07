import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class OfferActionsRow extends StatelessWidget {
  const OfferActionsRow({super.key, required this.busy, required this.onAccept, required this.onDecline});

  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AmansiButton(label: l10n.acceptAction, onPressed: busy ? null : onAccept),
        ),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: AmansiButton(
            label: l10n.declineAction,
            onPressed: busy ? null : onDecline,
            backgroundColor: AmansiColors.danger.withValues(alpha: 0.14),
            foregroundColor: AmansiColors.danger,
          ),
        ),
      ],
    );
  }
}
