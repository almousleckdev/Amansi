import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/shell_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/providers/address_list_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../application/restaurant_filter.dart';
import '../../data/category_icon.dart';
import '../providers/category_list_provider.dart';
import '../providers/nearby_storefront_list_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/restaurant_filter_bar.dart';
import '../widgets/restaurant_results.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _panelRadius = Radius.circular(24);

  RestaurantFilter _filter = const RestaurantFilter();

  void _openSearch() {
    ref.read(exploreSearchRequestProvider.notifier).state++;
    ref.read(shellTabProvider.notifier).state = ShellTab.explore;
  }

  Future<void> _refresh() async {
    ref.invalidate(addressListProvider);
    ref.invalidate(categoryListProvider);
    ref.invalidate(nearbyStorefrontListProvider);
    try {
      await Future.wait([
        ref.read(categoryListProvider.future),
        ref.read(nearbyStorefrontListProvider.future),
      ]);
    } catch (_) {}
  }

  Widget _locationText(String text) => Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedAddress = ref.watch(selectedAddressProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      body: Column(
        children: [
          HomeHeader(
            onLocationTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AddressListScreen()),
            ),
            onChatTap: () => showAmansiMessage(context, l10n.featureComingSoonMessage),
            onSearchTap: _openSearch,
            locationLabel: selectedAddress.when(
              loading: () => const ShimmerLine(width: 120),
              error: (_, _) => _locationText(l10n.errorGeneric),
              data: (address) => _locationText(address?.fullAddress ?? l10n.noSavedAddressesYet),
            ),
          ),
          Expanded(
            child: AmansiRefreshableList(
              onRefresh: _refresh,
              children: [
                ColoredBox(
                  color: AmansiColors.primarySoft,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(AmansiSpacing.m - 4, AmansiSpacing.m - 4, AmansiSpacing.m - 4, AmansiSpacing.m - 4),
                    decoration: const BoxDecoration(
                      color: AmansiColors.surface,
                      borderRadius: BorderRadius.vertical(top: _panelRadius),
                    ),
                    child: _Categories(),
                  ),
                ),
                const SizedBox(height: AmansiSpacing.m - 4),
                RestaurantFilterBar(filter: _filter, onChanged: (filter) => setState(() => _filter = filter)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.s),
                  child: Text(l10n.nearbyRestaurantsTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, 0, AmansiSpacing.m, 80),
                  child: RestaurantResults(
                    filter: _filter,
                    onClearFilters: () => setState(() => _filter = const RestaurantFilter()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Categories extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref.watch(categoryListProvider).when(
          loading: () => const Row(
            children: [
              ShimmerBox(width: 48, height: 48, borderRadius: 14),
              SizedBox(width: AmansiSpacing.m),
              ShimmerBox(width: 48, height: 48, borderRadius: 14),
              SizedBox(width: AmansiSpacing.m),
              ShimmerBox(width: 48, height: 48, borderRadius: 14),
            ],
          ),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(categoryListProvider)),
          data: (items) => items.isEmpty
              ? Text(l10n.allCategoriesEmptyMessage)
              : AmansiPagedGrid(
                  children: [
                    for (final category in items)
                      AmansiCategoryTile(
                        glyph: categoryIconFor(category.name),
                        label: category.name,
                        onTap: () => showAmansiMessage(context, l10n.categoryComingSoonMessage),
                      ),
                  ],
                ),
        );
  }
}
