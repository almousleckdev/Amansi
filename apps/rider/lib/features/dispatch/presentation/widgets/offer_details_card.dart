import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/offer_dto.dart';
import 'offer_actions_row.dart';
import 'offer_earning_row.dart';
import 'offer_party_row.dart';

class OfferDetailsCard extends StatelessWidget {
  const OfferDetailsCard({
    super.key,
    required this.offer,
    required this.busy,
    required this.onAccept,
    required this.onDecline,
  });

  final OfferDto offer;
  final bool busy;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dropoff = offer.dropoff;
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
          OfferPartyRow(
            icon: AmansiIcons.restaurant,
            title: offer.pickup.name,
            subtitle: offer.pickup.address,
            leg: offer.toPickup,
            highlightLeg: true,
          ),
          const AmansiDivider(spacing: AmansiSpacing.m),
          OfferPartyRow(
            icon: AmansiIcons.profile,
            title: l10n.clientLabel,
            subtitle: dropoff.address.isEmpty ? dropoff.landmark : dropoff.address,
            leg: offer.delivery,
          ),
          const AmansiDivider(spacing: AmansiSpacing.m),
          OfferEarningRow(deliveryFee: offer.deliveryFee, totalEarning: offer.driverEarning),
          const SizedBox(height: AmansiSpacing.m),
          OfferActionsRow(busy: busy, onAccept: onAccept, onDecline: onDecline),
        ],
      ),
    );
  }
}
