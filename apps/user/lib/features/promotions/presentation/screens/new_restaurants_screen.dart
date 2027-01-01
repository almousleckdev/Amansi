import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/location_offers_dto.dart';
import '../providers/new_restaurants_provider.dart';
import '../widgets/new_restaurant_card.dart';

class NewRestaurantsScreen extends ConsumerWidget {
  const NewRestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offers = ref.watch(newRestaurantOffersProvider).valueOrNull ?? const {};
    final now = ref.watch(clockProvider)();
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.newRestaurantsTitle),
      body: AmansiRefreshableList(
        onRefresh: () async {
          ref.invalidate(newRestaurantsProvider);
          try {
            await ref.read(newRestaurantsProvider.future);
          } catch (_) {}
        },
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: ref
            .watch(newRestaurantsProvider)
            .when(
              skipLoadingOnReload: true,
              loading: () => const [ShimmerCard(), ShimmerCard()],
              error: (error, _) => [
                ErrorRetryView(error: error, onRetry: () => ref.invalidate(newRestaurantsProvider)),
              ],
              data: (restaurants) => [
                Text(
                  restaurants.isEmpty ? l10n.newRestaurantsEmpty : l10n.newRestaurantsIntro,
                  style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
                ),
                for (final restaurant in restaurants)
                  Padding(
                    padding: const EdgeInsets.only(top: AmansiSpacing.s + AmansiSpacing.xs),
                    child: NewRestaurantCard(
                      restaurant: restaurant,
                      offers: offers[restaurant.location.id] ?? LocationOffersDto.none,
                      now: now,
                    ),
                  ),
              ],
            ),
      ),
    );
  }
}
