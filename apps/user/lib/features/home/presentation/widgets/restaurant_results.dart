import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/restaurant_filter.dart';
import '../providers/nearby_storefront_list_provider.dart';
import 'storefront_restaurant_card.dart';

class RestaurantResults extends ConsumerWidget {
  const RestaurantResults({super.key, required this.filter, required this.onClearFilters});

  final RestaurantFilter filter;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref.watch(nearbyStorefrontListProvider).when(
          skipLoadingOnReload: true,
          loading: () => const Column(children: [ShimmerCard(), ShimmerCard()]),
          error: (error, _) => ErrorRetryView(
            error: error,
            onRetry: () => ref.invalidate(nearbyStorefrontListProvider),
          ),
          data: (locations) {
            if (locations.isEmpty) return _Message(text: l10n.noNearbyRestaurantsMessage);
            final shown = filter.apply(locations);
            if (shown.isEmpty) {
              return _Message(text: l10n.noRestaurantsMatchMessage, actionLabel: l10n.clearFiltersAction, onAction: onClearFilters);
            }
            return Column(
              children: [
                for (final location in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m - 4),
                    child: StorefrontRestaurantCard(location: location),
                  ),
              ],
            );
          },
        );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.l),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AmansiColors.textMuted)),
          if (label != null) AmansiTextButton(label: label, onPressed: onAction),
        ],
      ),
    );
  }
}
