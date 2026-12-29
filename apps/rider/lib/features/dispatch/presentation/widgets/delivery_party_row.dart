import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/leg_dto.dart';
import 'contact_icon_button.dart';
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
    this.unreadCount = 0,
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
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
          if (onChat != null) ...[
            ContactIconButton(
              icon: AmansiIcons.chat,
              label: l10n.chatAction,
              onPressed: onChat,
              unreadCount: unreadCount,
            ),
            const SizedBox(width: AmansiSpacing.s),
          ],
          ContactIconButton(icon: AmansiIcons.phone, label: l10n.callAction, onPressed: onCall),
        ],
      ],
    );
  }
}
