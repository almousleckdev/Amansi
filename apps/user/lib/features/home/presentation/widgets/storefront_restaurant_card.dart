import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../../../pricing/data/pricing_rules_dto.dart';
import '../../../promotions/data/location_offers_dto.dart';
import '../../../promotions/presentation/promotion_label.dart';
import '../../data/storefront_location_dto.dart';
import '../../data/storefront_status.dart';
import 'restaurant_dish_previews.dart';

class StorefrontRestaurantCard extends StatelessWidget {
  const StorefrontRestaurantCard({
    super.key,
    required this.location,
    this.offers = LocationOffersDto.none,
    this.pricing,
  });

  final StorefrontLocationDto location;
  final LocationOffersDto offers;
  final PricingRulesDto? pricing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOpen = location.availability == 'OPEN';
    final detail = describeAvailability(l10n, availability: location.availability, nextOpensAt: location.nextOpensAt);
    final distance = location.distanceMeters;
    final localeName = Localizations.localeOf(context).languageCode;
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
      minOrderLabel: pricing == null ? null : l10n.restaurantMinOrder(_money(pricing!.minimumOrder, localeName)),
      deliveryLabel: _deliveryLabel(l10n, localeName),
      offerTags: offerChips(l10n, offers, localeName),
      canOrder: location.canOrder,
      cannotOrderReasonText: describeCannotOrderReason(l10n, location.cannotOrderReason),
      footer: location.previewProducts.isEmpty
          ? null
          : RestaurantDishPreviews(products: location.previewProducts, localeName: localeName),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => RestaurantScreen(locationId: location.id))),
    );
  }

  String? _deliveryLabel(AppLocalizations l10n, String localeName) {
    final distance = location.distanceMeters;
    final rules = pricing;
    if (distance == null || rules == null) return null;
    final fee = offers.hasFreeDelivery ? 0 : rules.estimateDeliveryFee(distance);
    if (fee == null) return null;
    return fee == 0 ? l10n.promotionFreeDelivery : l10n.restaurantDeliveryEstimate(_money(fee, localeName));
  }

  static String _money(int amount, String localeName) =>
      MoneyDto(amountMinorUnits: amount, currency: 'XOF').format(localeName);
}
