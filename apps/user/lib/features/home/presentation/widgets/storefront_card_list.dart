import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../pricing/presentation/providers/pricing_rules_provider.dart';
import '../../../promotions/data/location_offers_dto.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../data/storefront_location_dto.dart';
import 'storefront_restaurant_card.dart';

class StorefrontCardList extends ConsumerWidget {
  const StorefrontCardList({super.key, required this.locations});

  final List<StorefrontLocationDto> locations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offers = ref.watch(nearbyOffersProvider).valueOrNull ?? const {};
    final pricing = ref.watch(pricingRulesProvider).valueOrNull;
    return Column(
      children: [
        for (final location in locations)
          Padding(
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m - 4),
            child: StorefrontRestaurantCard(
              location: location,
              offers: offers[location.id] ?? LocationOffersDto.none,
              pricing: pricing,
            ),
          ),
      ],
    );
  }
}
