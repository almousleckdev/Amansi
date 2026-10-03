import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../addresses/presentation/providers/address_list_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../restaurant/presentation/screens/restaurant_screen.dart';
import '../../data/category_icon.dart';
import '../../data/storefront_status.dart';
import '../providers/category_list_provider.dart';
import '../providers/nearby_storefront_list_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _showComingSoon(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final categories = ref.watch(categoryListProvider);
    final nearby = ref.watch(nearbyStorefrontListProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AppBar(
        backgroundColor: AmansiColors.primary,
        foregroundColor: Colors.white,
        centerTitle: false,
        titleSpacing: AmansiSpacing.m,
        title: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on_outlined, color: Colors.white),
              const SizedBox(width: AmansiSpacing.xs),
              Flexible(
                child: selectedAddress.when(
                  loading: () => const ShimmerLine(width: 120),
                  error: (_, _) => Text(
                    l10n.errorGeneric,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  data: (address) => Text(
                    address?.landmark ?? l10n.noSavedAddressesYet,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white, size: 18),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline, color: Colors.white),
            onPressed: null,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AmansiSpacing.m,
              0,
              AmansiSpacing.m,
              AmansiSpacing.m,
            ),
            child: AmansiSearchBar(
              hintText: l10n.searchRestaurantOrDishHint,
              readOnly: true,
              onTap: () => _showComingSoon(context, l10n.searchComingSoonMessage),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(addressListProvider);
          ref.invalidate(categoryListProvider);
          ref.invalidate(nearbyStorefrontListProvider);
          try {
            await Future.wait([
              ref.read(categoryListProvider.future),
              ref.read(nearbyStorefrontListProvider.future),
            ]);
          } catch (_) {}
        },
        child: ListView(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          children: [
            const SizedBox(height: AmansiSpacing.s),
            categories.when(
              loading: () => const Row(
                children: [
                  ShimmerBox(width: 64, height: 64, borderRadius: 32),
                  SizedBox(width: AmansiSpacing.m),
                  ShimmerBox(width: 64, height: 64, borderRadius: 32),
                ],
              ),
              error: (error, _) => ErrorRetryView(
                error: error,
                onRetry: () => ref.invalidate(categoryListProvider),
              ),
              data: (items) => items.isEmpty
                  ? Text(l10n.allCategoriesEmptyMessage)
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisExtent: 100,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final category = items[index];
                        return AmansiCategoryTile(
                          icon: categoryIconFor(category.name),
                          label: category.name,
                          onTap: () =>
                              _showComingSoon(context, l10n.categoryComingSoonMessage),
                        );
                      },
                    ),
            ),
            const SizedBox(height: AmansiSpacing.l),
            Text(
              l10n.nearbyRestaurantsTitle,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: AmansiSpacing.s),
            nearby.when(
              loading: () => const Column(
                children: [ShimmerCard(), ShimmerCard()],
              ),
              error: (error, _) => ErrorRetryView(
                error: error,
                onRetry: () => ref.invalidate(nearbyStorefrontListProvider),
              ),
              data: (items) => items.isEmpty
                  ? Text(l10n.noNearbyRestaurantsMessage)
                  : Column(
                      children: items
                          .map(
                            (location) => AmansiRestaurantCard(
                              name: location.businessDisplayName,
                              logoUrl: location.businessLogoUrl,
                              distanceKm: location.distanceMeters != null
                                  ? location.distanceMeters! / 1000
                                  : null,
                              statusText: describeAvailability(
                                l10n,
                                availability: location.availability,
                                nextOpensAt: location.nextOpensAt,
                              ),
                              canOrder: location.canOrder,
                              cannotOrderReasonText:
                                  describeCannotOrderReason(l10n, location.cannotOrderReason),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => RestaurantScreen(
                                    locationId: location.id,
                                    title: location.businessDisplayName,
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
