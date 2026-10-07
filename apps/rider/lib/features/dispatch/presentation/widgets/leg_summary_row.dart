import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/leg_dto.dart';

class LegSummaryRow extends StatelessWidget {
  const LegSummaryRow({super.key, required this.leg, required this.icon, this.emphasized = false});

  final LegDto leg;
  final AmansiIconData icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Row(
      children: [
        AmansiIcon(icon, size: emphasized ? 22 : 16, color: AmansiColors.primary),
        const SizedBox(width: AmansiSpacing.s),
        Flexible(
          child: Text(
            l10n.distanceAndMinutes(formatKilometers(leg.kilometers, localeName), leg.minutes),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: emphasized ? 18 : 14,
              fontWeight: emphasized ? FontWeight.w600 : FontWeight.w500,
              color: emphasized ? AmansiColors.primary : AmansiColors.textMuted,
            ),
          ),
        ),
      ],
    );
  }
}
