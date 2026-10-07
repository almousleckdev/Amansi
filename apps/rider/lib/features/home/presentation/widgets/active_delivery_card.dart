import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/delivery_dto.dart';

class ActiveDeliveryCard extends StatelessWidget {
  const ActiveDeliveryCard({super.key, required this.delivery, required this.onOpen});

  final DeliveryDto delivery;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiTappable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.primary,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: Row(
          children: [
            const AmansiIcon(AmansiIcons.rider, color: AmansiColors.surface, size: 32),
            const SizedBox(width: AmansiSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.activeDeliveryTitle,
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${l10n.activeDeliveryReference(delivery.orderReference)} · ${delivery.pickup.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AmansiColors.surface.withValues(alpha: 0.85), fontSize: 14),
                  ),
                ],
              ),
            ),
            Text(
              l10n.viewAction,
              style: const TextStyle(color: AmansiColors.surface, fontWeight: FontWeight.w600),
            ),
            const AmansiIcon(AmansiIcons.chevronRight, color: AmansiColors.surface, size: 20),
          ],
        ),
      ),
    );
  }
}
