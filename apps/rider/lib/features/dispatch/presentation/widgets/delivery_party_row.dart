import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/leg_dto.dart';
import 'call_pill_button.dart';
import 'leg_summary_row.dart';

class DeliveryPartyRow extends StatelessWidget {
  const DeliveryPartyRow({
    super.key,
    required this.icon,
    required this.role,
    required this.name,
    required this.leg,
    required this.onCall,
  });

  static const _badgeSize = 48.0;

  final AmansiIconData icon;
  final String role;
  final String name;
  final LegDto? leg;
  final VoidCallback? onCall;

  @override
  Widget build(BuildContext context) {
    final legToShow = leg;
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
                role,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AmansiColors.primary),
              ),
              Text(
                name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
              ),
              if (legToShow != null) ...[
                const SizedBox(height: AmansiSpacing.xs),
                LegSummaryRow(leg: legToShow, icon: AmansiIcons.place),
              ],
            ],
          ),
        ),
        const SizedBox(width: AmansiSpacing.s),
        CallPillButton(onPressed: onCall),
      ],
    );
  }
}
