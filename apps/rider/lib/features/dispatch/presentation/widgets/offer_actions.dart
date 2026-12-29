import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';

class OfferActions extends StatelessWidget {
  const OfferActions({super.key, required this.busy, required this.onAccept, required this.onDecline});

  static const _declineHeight = 44.0;

  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmansiButton(
          label: l10n.acceptAction,
          pill: true,
          backgroundColor: AmansiColors.accent,
          foregroundColor: AmansiColors.textPrimary,
          onPressed: busy ? null : onAccept,
        ),
        const SizedBox(height: AmansiSpacing.xs),
        SizedBox(
          height: _declineHeight,
          child: AmansiTextButton(
            label: l10n.declineAction,
            color: AmansiColors.danger,
            onPressed: busy ? null : onDecline,
          ),
        ),
      ],
    );
  }
}
