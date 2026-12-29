import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../home/presentation/widgets/results_message.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../application/top_rated_places.dart';
import 'explore_photo_wall.dart';
import 'explore_ranking.dart';
import 'explore_section_title.dart';

class ExploreFeed extends ConsumerWidget {
  const ExploreFeed({super.key});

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
          data: (places) {
            if (places.isEmpty) return ResultsMessage(text: l10n.noNearbyRestaurantsMessage);
            final ranking = topRatedPlaces(places);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ranking.isNotEmpty) ...[
                  ExploreSectionTitle(title: l10n.exploreRankingTitle),
                  ExploreRanking(places: ranking),
                ],
                ExploreSectionTitle(title: l10n.exploreDiscoverTitle),
                ExplorePhotoWall(places: places, offers: offers),
              ],
            );
          },
        );
  }
}
