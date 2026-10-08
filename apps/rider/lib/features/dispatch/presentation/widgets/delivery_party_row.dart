import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/leg_dto.dart';
import 'call_pill_button.dart';
import 'chat_pill_button.dart';
import 'leg_summary_row.dart';

class DeliveryPartyRow extends StatelessWidget {
  const DeliveryPartyRow({
    super.key,
    required this.icon,
    required this.role,
    required this.name,
    required this.leg,
    required this.onCall,
    this.onChat,
    this.imageUrl,
    this.showContact = true,
  });

  static const _badgeSize = 48.0;

  final AmansiIconData icon;
  final String role;
  final String name;
  final LegDto? leg;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final String? imageUrl;
  final bool showContact;

  @override
  Widget build(BuildContext context) {
    final legToShow = leg;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AmansiAvatar(
          imageUrl: imageUrl,
          size: _badgeSize,
          backgroundColor: AmansiColors.surfaceMuted,
          placeholder: icon,
        ),
        const SizedBox(width: AmansiSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
              ),
              Text(
                name,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.textPrimary),
              ),
              if (legToShow != null) ...[
                const SizedBox(height: AmansiSpacing.xs),
                LegSummaryRow(leg: legToShow, icon: AmansiIcons.place),
              ],
            ],
          ),
        ),
        if (showContact) ...[
          const SizedBox(width: AmansiSpacing.s),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CallPillButton(onPressed: onCall),
              if (onChat != null) ...[const SizedBox(height: AmansiSpacing.s), ChatPillButton(onPressed: onChat)],
            ],
          ),
        ],
      ],
    );
  }
}
