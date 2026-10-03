import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../home/data/storefront_status.dart';

class RestaurantHeader extends StatelessWidget {
  const RestaurantHeader({super.key, required this.location});

  final StorefrontLocationDto location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusText = describeAvailability(
      l10n,
      availability: location.availability,
      nextOpensAt: location.nextOpensAt,
    );
    final cannotOrderText = describeCannotOrderReason(l10n, location.cannotOrderReason);
    final showBanner = !location.canOrder && cannotOrderText != null && cannotOrderText != statusText;

    return Padding(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AmansiLogoImage(url: location.businessLogoUrl, size: 64),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.businessDisplayName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      location.address,
                      style: const TextStyle(color: AmansiColors.textMuted),
                    ),
                    Text(
                      statusText,
                      style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showBanner) ...[
            const SizedBox(height: AmansiSpacing.m),
            _StatusBanner(message: cannotOrderText),
          ],
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AmansiSpacing.s),
      decoration: BoxDecoration(
        color: AmansiColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message, style: const TextStyle(color: AmansiColors.danger)),
    );
  }
}
