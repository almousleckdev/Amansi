import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/leg_dto.dart';
import 'leg_summary_row.dart';

class OfferPartyRow extends StatelessWidget {
  const OfferPartyRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.leg,
    this.highlightLeg = false,
  });

  static const _badgeSize = 48.0;

  final AmansiIconData icon;
  final String title;
  final String subtitle;
  final LegDto leg;
  final bool highlightLeg;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiIconBadge(icon: icon, size: _badgeSize),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AmansiColors.primary),
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
              const SizedBox(height: AmansiSpacing.xs),
              LegSummaryRow(leg: leg, icon: AmansiIcons.place, emphasized: highlightLeg),
            ],
          ),
        ),
      ],
    );
  }
}
