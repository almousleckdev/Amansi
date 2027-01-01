import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import '../../../user_auth/presentation/guest/require_sign_in.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../booking/presentation/widgets/booking_tab.dart';
import '../../../promotions/presentation/widgets/promotion_banners.dart';
import '../../../reviews/presentation/widgets/reviews_view.dart';
import '../../../footprint/presentation/providers/footprint_recorder_provider.dart';
import '../../../wishlist/presentation/providers/wishlist_status_controller.dart';
import '../../application/restaurant_share_text.dart';
import '../../data/menu_product_dto.dart';
import '../../data/restaurant_menu_dto.dart';
import '../actions/open_restaurant_chat.dart';
import '../actions/submit_to_cart.dart';
import '../providers/restaurant_menu_provider.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/choose_options_dialog.dart';
import '../widgets/item_sheet.dart';
import '../widgets/menu_product_action.dart';
import '../widgets/menu_section.dart';
import '../widgets/menu_sections.dart';
import '../widgets/restaurant_header.dart';
import '../widgets/restaurant_hero.dart';
import '../widgets/restaurant_hero_actions.dart';
import '../widgets/restaurant_info_tab.dart';
import '../widgets/restaurant_menu_sliver.dart';
import '../widgets/restaurant_tabs_header.dart';
import '../widgets/restaurant_top_bar.dart';
import '../widgets/set_menu_offers.dart';

enum _RestaurantTab { menu, reviews, info, book }

class RestaurantScreen extends ConsumerStatefulWidget {
  const RestaurantScreen({super.key, required this.locationId, this.dishId});

  final String locationId;
  final String? dishId;

  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen> with PeriodicRefresh<RestaurantScreen> {
  final ScrollController _pageController = ScrollController();
  _RestaurantTab _tab = _RestaurantTab.menu;
  late String? _dishToOpen = widget.dishId;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void refreshFromServer() => ref.invalidate(restaurantMenuProvider(widget.locationId));

  Future<void> _toggleWishlist(StorefrontLocationDto location) async {
    if (!await requireSignIn(context, ref)) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      final saved = await ref.read(wishlistStatusProvider(location.businessId).notifier).toggle();
      if (mounted) {
        showAmansiMessage(context, saved ? l10n.wishlistAdded : l10n.wishlistRemoved, tone: AmansiMessageTone.success);
      }
    } on ApiException catch (error) {
      if (mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
    }
  }

  Map<String, int> _quantitiesInCart() {
    final cart = ref.watch(cartProvider).valueOrNull;
    if (cart == null || cart.location?.id != widget.locationId) return const {};
    final quantities = <String, int>{};
    for (final line in cart.lines) {
      quantities.update(line.productId, (count) => count + line.quantity, ifAbsent: () => line.quantity);
    }
    return quantities;
  }

  void _openAskedDish(RestaurantMenuDto menu) {
    final dishId = _dishToOpen;
    if (dishId == null) return;
    _dishToOpen = null;
    final dish = menu.allProducts.where((product) => product.id == dishId).firstOrNull;
    if (dish == null || !menu.location.canOrder) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openItem(dish);
    });
  }

  void _openItem(MenuProductDto product) =>
      showItemSheet(context: context, locationId: widget.locationId, product: product);

  void _chooseOptions(MenuProductDto product) => ChooseOptionsDialog.show(
    context,
    product: product,
    onSubmit: submitToCart(ref, locationId: widget.locationId, productId: product.id),
  );

  void _share(StorefrontLocationDto location) {
    ref.read(externalActionsProvider).share(restaurantShareText(location));
  }

  List<MenuSection> _sections(RestaurantMenuDto menu, AppLocalizations l10n) => [
    if (menu.promotedProducts case final promoted when promoted.isNotEmpty)
      MenuSection(id: 'promoted', title: l10n.menuPromotedSection, products: promoted),
    ...menuSections(menu, l10n),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menu = ref.watch(restaurantMenuProvider(widget.locationId));
    final cart = ref.watch(cartProvider).valueOrNull;
    final showCartBar = cart != null && !cart.isEmpty;
    final inOtherRestaurant = showCartBar && cart.location?.id != widget.locationId;

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      bottomNavigationBar: showCartBar
          ? CartSummaryBar(
              cart: cart,
              otherRestaurantName: inOtherRestaurant ? cart.location?.businessDisplayName : null,
            )
          : null,
      body: CustomScrollView(
        controller: _pageController,
        slivers: menu.when(
          skipLoadingOnReload: true,
          skipError: true,
          loading: () => [_topBar(), const SliverToBoxAdapter(child: RestaurantHero(card: ShimmerCard()))],
          error: (error, _) => [
            _topBar(),
            const SliverToBoxAdapter(
              child: RestaurantHero(card: SizedBox(height: AmansiSpacing.xl)),
            ),
            SliverToBoxAdapter(
              child: ErrorRetryView(
                error: error,
                onRetry: () => ref.invalidate(restaurantMenuProvider(widget.locationId)),
              ),
            ),
          ],
          data: (data) => _content(context, l10n, data),
        ),
      ),
    );
  }

  Widget _topBar({StorefrontLocationDto? location, bool favorited = false}) => PinnedOverlaySliver(
    child: RestaurantTopBar(
      scrollController: _pageController,
      title: location?.businessDisplayName,
      actionsBuilder: location == null
          ? null
          : ({required onLight}) => RestaurantHeroActions(
              favorited: favorited,
              onLight: onLight,
              onFavorite: () => _toggleWishlist(location),
              onChat: () => openRestaurantChat(context, ref, businessId: location.businessId),
              onShare: () => _share(location),
            ),
    ),
  );

  List<Widget> _content(BuildContext context, AppLocalizations l10n, RestaurantMenuDto menu) {
    final location = menu.location;
    _openAskedDish(menu);
    ref.watch(footprintRecorderProvider(location.businessId));
    return [
      _topBar(
        location: location,
        favorited: ref.watch(wishlistStatusProvider(location.businessId)).valueOrNull ?? false,
      ),
      SliverToBoxAdapter(
        child: RestaurantHero(
          coverImageUrl: location.businessCoverImageUrl,
          card: RestaurantHeader(location: location),
        ),
      ),
      SliverToBoxAdapter(child: PromotionBanners(locationId: widget.locationId)),
      SliverToBoxAdapter(child: SetMenuOffers(menu: menu)),
      PinnedHeaderSliver(
        child: RestaurantTabsHeader(
          labels: [
            l10n.restaurantTabMenu,
            _reviewsLabel(l10n, location),
            l10n.restaurantTabInfo,
            l10n.restaurantTabBook,
          ],
          selectedIndex: _tab.index,
          onChanged: (index) => setState(() => _tab = _RestaurantTab.values[index]),
        ),
      ),
      switch (_tab) {
        _RestaurantTab.menu => RestaurantMenuSliver(
          sections: _sections(menu, l10n),
          scrollController: _pageController,
          onProductTap: location.canOrder ? _openItem : null,
          quantitiesInCart: _quantitiesInCart(),
          restaurantIsNew: location.newSince != null,
          pinnedHeight: RestaurantTopBar.heightOf(context) + RestaurantTabsHeader.heightOf(context),
          productActionBuilder: location.canOrder
              ? (product) => MenuProductAction(
                  key: ValueKey('menu-action-${product.id}'),
                  locationId: widget.locationId,
                  product: product,
                  onChoose: () => _chooseOptions(product),
                )
              : null,
        ),
        _RestaurantTab.reviews => SliverToBoxAdapter(child: ReviewsView(locationId: widget.locationId)),
        _RestaurantTab.info => SliverToBoxAdapter(child: RestaurantInfoTab(location: location)),
        _RestaurantTab.book => SliverToBoxAdapter(
          child: BookingTab(locationId: widget.locationId, menu: menu),
        ),
      },
    ];
  }

  String _reviewsLabel(AppLocalizations l10n, StorefrontLocationDto location) {
    final rating = location.rating;
    return rating == null ? l10n.restaurantTabReviews : l10n.restaurantTabReviewsCount(rating.count);
  }
}
