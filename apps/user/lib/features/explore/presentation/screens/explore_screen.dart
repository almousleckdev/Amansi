import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../addresses/presentation/providers/current_device_location_provider.dart';
import '../../../../app/shell_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../checkout/presentation/providers/checkout_providers.dart';
import '../../../home/application/restaurant_filter.dart';
import '../../../promotions/application/featured_offer.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../../../home/presentation/providers/nearby_storefront_list_provider.dart';
import '../../../home/presentation/providers/no_restaurant_nearby_provider.dart';
import '../../../home/presentation/widgets/restaurant_filter_bar.dart';
import '../../../home/presentation/widgets/restaurant_results.dart';
import '../widgets/explore_banner.dart';
import '../widgets/explore_coupon_banner.dart';
import '../widgets/explore_feed.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  RestaurantFilter _filter = const RestaurantFilter();

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _showTableBooking() => setState(() => _filter = _filter.copyWith(tableBooking: true));

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = const RestaurantFilter());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen<int>(exploreSearchRequestProvider, (_, _) => _searchFocus.requestFocus());
    ref.listen<int>(
      exploreOffersRequestProvider,
      (_, _) => setState(() => _filter = _filter.copyWith(withOffers: true)),
    );
    ref.listen<int>(exploreBookingRequestProvider, (_, _) => _showTableBooking());
    final coupon = bestListedCoupon(ref.watch(nearbyOffersProvider).valueOrNull ?? const {});
    final noRestaurant = ref.watch(noRestaurantNearbyProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: Column(
        children: [
          ColoredBox(
            color: AmansiColors.surface,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: AmansiSpacing.s, bottom: AmansiSpacing.s + AmansiSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, AmansiSpacing.s),
                      child: Text(l10n.exploreTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
                      child: AmansiSearchBar(
                        hintText: l10n.searchRestaurantHint,
                        controller: _search,
                        focusNode: _searchFocus,
                        backgroundColor: AmansiColors.surface,
                        outlined: true,
                        onChanged: (value) => setState(() => _filter = _filter.copyWith(query: value)),
                        actionLabel: l10n.searchAction,
                        onAction: _searchFocus.unfocus,
                      ),
                    ),
                    if (!noRestaurant) ...[
                      const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
                      RestaurantFilterBar(
                        filter: _filter,
                        chipBackground: AmansiColors.surfaceMuted,
                        onChanged: (filter) => setState(() => _filter = filter),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: AmansiRefreshableList(
              onRefresh: () async {
                await ref.read(currentDeviceLocationProvider.notifier).refresh();
                ref.invalidate(nearbyOffersProvider);
                ref.invalidate(nearbyStorefrontListProvider);
                try {
                  await ref.read(nearbyStorefrontListProvider.future);
                } catch (_) {}
              },
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m - 4, AmansiSpacing.m, 80),
              children: [
                if (_filter.isActive)
                  RestaurantResults(filter: _filter, onClearFilters: _clearFilters)
                else ...[
                  if (noRestaurant)
                    const SizedBox.shrink()
                  else if (coupon != null)
                    ExploreCouponBanner(
                      coupon: coupon,
                      onAction: () {
                        ref.read(couponChoiceProvider.notifier).state = coupon.code;
                        showAmansiMessage(
                          context,
                          l10n.couponAppliedMessage(coupon.code),
                          tone: AmansiMessageTone.success,
                        );
                      },
                    )
                  else
                    ExploreBanner(onAction: _showTableBooking),
                  const ExploreFeed(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
