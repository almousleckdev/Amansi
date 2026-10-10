import '../../../referrals/presentation/screens/scan_invitation_screen.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import 'package:amansi_chat/amansi_chat.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/shell_providers.dart';
import '../../../notifications/presentation/providers/unread_count_provider.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../addresses/presentation/providers/address_list_provider.dart';
import '../../../addresses/presentation/providers/selected_address_provider.dart';
import '../../../addresses/presentation/screens/address_list_screen.dart';
import '../../application/restaurant_filter.dart';
import '../../data/category_icon.dart';
import '../../../promotions/presentation/providers/active_promotions_provider.dart';
import '../widgets/offers_section.dart';
import '../providers/category_list_provider.dart';
import '../providers/nearby_storefront_list_provider.dart';
import '../widgets/home_header.dart';
import '../widgets/home_panel_corner_band.dart';
import 'category_browse_screen.dart';
import '../widgets/restaurant_filter_bar.dart';
import '../widgets/restaurant_results.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _panelRadius = Radius.circular(24);

  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0);
  RestaurantFilter _filter = const RestaurantFilter();

  @override
  void dispose() {
    _scrollOffset.dispose();
    super.dispose();
  }

  bool _trackScroll(ScrollNotification notification) {
    if (notification.depth == 0) _scrollOffset.value = notification.metrics.pixels;
    return false;
  }

  void _openSearch() {
    ref.read(exploreSearchRequestProvider.notifier).state++;
    ref.read(shellTabProvider.notifier).state = ShellTab.explore;
  }

  void _openOffers() {
    ref.read(exploreOffersRequestProvider.notifier).state++;
    ref.read(shellTabProvider.notifier).state = ShellTab.explore;
  }

  Future<void> _refresh() async {
    ref.invalidate(nearbyOffersProvider);
    ref.invalidate(addressListProvider);
    ref.invalidate(categoryListProvider);
    ref.invalidate(nearbyStorefrontListProvider);
    try {
      await Future.wait([ref.read(categoryListProvider.future), ref.read(nearbyStorefrontListProvider.future)]);
    } catch (_) {}
  }

  Future<void> _openSignedIn(Widget screen) async {
    if (!await requireSignIn(context, ref)) return;
    if (mounted) Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Future<void> _openChat() async {
    if (!await requireSignIn(context, ref)) return;
    if (mounted) ChatNavigation.openList(context);
  }

  Widget _locationText(String text) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedAddress = ref.watch(selectedAddressProvider);
    final signedIn = ref.watch(isSignedInProvider);

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      body: Column(
        children: [
          HomeHeader(
            onLocationTap: () => _openSignedIn(const AddressListScreen()),
            onNotificationsTap: () => _openSignedIn(const NotificationsScreen()),
            unreadCount: ref.watch(unreadCountProvider).valueOrNull ?? 0,
            chatUnreadCount: ref.watch(chatUnreadProvider).valueOrNull ?? 0,
            onChatTap: _openChat,
            onScanTap: () => _openSignedIn(const ScanInvitationScreen()),
            onSearchTap: _openSearch,
            locationLabel: selectedAddress.when(
              loading: () => const ShimmerLine(width: 120),
              error: (_, _) => _locationText(l10n.errorGeneric),
              data: (address) => _locationText(
                address?.shortAddress ?? (signedIn ? l10n.noSavedAddressesYet : l10n.guestLocationLabel),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                HomePanelCornerBand(scrollOffset: _scrollOffset, height: _panelRadius.x),
                NotificationListener<ScrollNotification>(
                  onNotification: _trackScroll,
                  child: AmansiRefreshableList(
                    onRefresh: _refresh,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AmansiSpacing.m - 4),
                        decoration: const BoxDecoration(
                          color: AmansiColors.surface,
                          borderRadius: BorderRadius.vertical(top: _panelRadius),
                        ),
                        child: _Categories(),
                      ),
                      OffersSection(onSeeAll: _openOffers),
                      const SizedBox(height: AmansiSpacing.m - 4),
                      RestaurantFilterBar(filter: _filter, onChanged: (filter) => setState(() => _filter = filter)),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AmansiSpacing.m,
                          AmansiSpacing.m,
                          AmansiSpacing.m,
                          AmansiSpacing.s,
                        ),
                        child: Text(
                          l10n.nearbyRestaurantsTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        ),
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
    return ref
        .watch(categoryListProvider)
        .when(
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
                  itemHeight: 100,
                  children: [
                    for (final (index, category) in items.indexed)
                      AmansiCategoryTile(
                        tint: AmansiCategoryTile.pastelAt(index),
                        glyph: categoryIconFor(category.name),
                        label: category.name,
                        logoUrl: category.iconUrl,
                        onTap: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => CategoryBrowseScreen(category: category))),
                      ),
                  ],
                ),
        );
  }
}
