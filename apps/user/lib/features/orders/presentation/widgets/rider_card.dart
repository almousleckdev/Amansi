import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/tracking_driver_dto.dart';

class RiderCard extends StatelessWidget {
  const RiderCard({super.key, required this.driver});

  final TrackingDriverDto driver;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final vehicle = driver.vehicleType;
    final plate = driver.plateNumber;
    final details = [?vehicle, ?plate].join(' · ');
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Row(
        children: [
          AmansiAvatar(
            imageUrl: driver.photoUrl,
            size: 44,
            backgroundColor: AmansiColors.surfaceMuted,
            placeholder: AmansiIcons.rider,
          ),
          const SizedBox(width: AmansiSpacing.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.trackingRiderTitle, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                Text(driver.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                if (details.isNotEmpty)
                  Text(details, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
