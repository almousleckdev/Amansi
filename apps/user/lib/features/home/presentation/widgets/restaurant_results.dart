import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../application/restaurant_filter.dart';
import '../providers/nearby_storefront_list_provider.dart';
import 'no_nearby_restaurants.dart';
import 'results_message.dart';
import 'storefront_card_list.dart';

class RestaurantResults extends ConsumerWidget {
  const RestaurantResults({super.key, required this.filter, required this.onClearFilters});

  final RestaurantFilter filter;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offers = ref.watch(nearbyOffersProvider).valueOrNull ?? const {};
    return ref
        .watch(nearbyStorefrontListProvider)
        .whenKeepingData(
          loading: () => const Column(children: [ShimmerCard(), ShimmerCard()]),
          error: (error, _) =>
              ErrorRetryView(error: error, onRetry: () => ref.invalidate(nearbyStorefrontListProvider)),
          data: (locations) {
            if (locations.isEmpty) return const NoNearbyRestaurants();
            final shown = filter.apply(locations, offers: offers);
            if (shown.isEmpty) {
              return ResultsMessage(
                text: l10n.noRestaurantsMatchMessage,
                actionLabel: l10n.clearFiltersAction,
                onAction: onClearFilters,
              );
            }
            return StorefrontCardList(locations: shown);
          },
        );
  }
}
