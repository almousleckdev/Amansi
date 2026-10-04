import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../../data/storefront_location_dto.dart';
import '../../data/storefront_status.dart';

class StorefrontRestaurantCard extends StatelessWidget {
  const StorefrontRestaurantCard({super.key, required this.location});

  final StorefrontLocationDto location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOpen = location.availability == 'OPEN';
    final detail = describeAvailability(
      l10n,
      availability: location.availability,
      nextOpensAt: location.nextOpensAt,
    );
    final distance = location.distanceMeters;
    return AmansiRestaurantCard(
      name: location.businessDisplayName,
      imageUrl: location.businessCoverImageUrl ?? location.businessLogoUrl,
      rating: location.rating?.average,
      ratingCount: location.rating?.count ?? 0,
      distanceKm: distance == null ? null : distance / 1000,
      address: location.address,
      statusLabel: isOpen ? l10n.openStatusLabel : l10n.closedStatusLabel,
      isOpen: isOpen,
      statusDetail: isOpen || detail == l10n.closedStatusLabel ? null : detail,
      tags: [if (location.acceptsBookings) l10n.tableBookingTag],
      canOrder: location.canOrder,
      cannotOrderReasonText: describeCannotOrderReason(l10n, location.cannotOrderReason),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => RestaurantScreen(locationId: location.id)),
      ),
    );
  }
}
