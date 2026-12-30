import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/formatting/distance_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/offer_dto.dart';
import '../../../dispatch/presentation/widgets/offer_actions.dart';
import 'offer_address_row.dart';
import 'offer_countdown_badge.dart';

class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
    required this.onOpen,
  });

  static const _badgeSize = 52.0;

  final OfferDto offer;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiTappable(
            onTap: onOpen,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: _badgeSize,
                  height: _badgeSize,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: AmansiColors.primary),
                  child: const AmansiIcon(AmansiIcons.restaurant, color: AmansiColors.surface, size: 26),
                ),
                const SizedBox(width: AmansiSpacing.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.newDeliveryOffer,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                      ),
                      Text(
                        offer.pickup.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                      ),
                      const SizedBox(height: AmansiSpacing.xs),
                      Text(
                        l10n.distanceAndMinutes(
                          formatKilometers(offer.toPickup.kilometers, localeName),
                          offer.toPickup.minutes,
                        ),
                        style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
                      ),
                    ],
                  ),
                ),
                OfferCountdownBadge(expiresAt: offer.expiresAt),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
          OfferAddressRow(icon: AmansiIcons.restaurant, text: offer.pickup.address),
          const SizedBox(height: AmansiSpacing.s),
          OfferAddressRow(
            icon: AmansiIcons.place,
            text: offer.dropoff.address.isEmpty ? offer.dropoff.landmark : offer.dropoff.address,
          ),
          const SizedBox(height: AmansiSpacing.m),
          Row(
            children: [
              Text(l10n.estimatedEarning, style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted)),
              const SizedBox(width: AmansiSpacing.m),
              Text(
                offer.driverEarning.formatWithCode(localeName),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AmansiColors.success),
              ),
            ],
          ),
          const SizedBox(height: AmansiSpacing.m),
          OfferActions(busy: busy, onAccept: onAccept, onDecline: onDecline),
        ],
      ),
    );
  }
}
