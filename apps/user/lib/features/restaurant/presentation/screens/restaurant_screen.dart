import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/providers/external_actions_provider.dart';
import '../../../../core/time/periodic_refresh.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../home/data/storefront_location_dto.dart';
import '../../../booking/presentation/widgets/booking_tab.dart';
import '../../../reviews/presentation/widgets/reviews_view.dart';
import '../../application/restaurant_share_text.dart';
import '../../data/restaurant_menu_dto.dart';
import '../providers/restaurant_menu_provider.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/item_sheet.dart';
import '../widgets/menu_product_tile.dart';
import '../widgets/restaurant_header.dart';
import '../widgets/restaurant_hero.dart';
import '../widgets/restaurant_hero_actions.dart';
import '../widgets/restaurant_info_tab.dart';

enum _RestaurantTab { menu, reviews, info, book }

class RestaurantScreen extends ConsumerStatefulWidget {
  const RestaurantScreen({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends ConsumerState<RestaurantScreen> with PeriodicRefresh<RestaurantScreen> {
  static const _uncategorizedId = 'uncategorized';

  final Map<String, GlobalKey> _sectionKeys = {};
  _RestaurantTab _tab = _RestaurantTab.menu;
  String? _selectedSectionId;

  @override
  void refreshFromServer() => ref.invalidate(restaurantMenuProvider(widget.locationId));

  GlobalKey _keyFor(String sectionId) => _sectionKeys.putIfAbsent(sectionId, GlobalKey.new);

  void _scrollTo(String sectionId) {
    setState(() => _selectedSectionId = sectionId);
    final sectionContext = _keyFor(sectionId).currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(sectionContext, duration: const Duration(milliseconds: 250));
  }

  void _showComingSoon() {
    showAmansiMessage(context, AppLocalizations.of(context).featureComingSoonMessage);
  }

  void _share(StorefrontLocationDto location) {
    ref.read(externalActionsProvider).share(restaurantShareText(location));
  }

  List<_MenuSection> _sections(RestaurantMenuDto menu, AppLocalizations l10n) => [
        for (final group in menu.menuGroups)
          if (group.products.isNotEmpty) _MenuSection(id: group.id, title: group.name, products: group.products),
        if (menu.uncategorized.isNotEmpty)
          _MenuSection(id: _uncategorizedId, title: l10n.uncategorizedGroupTitle, products: menu.uncategorized),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final menu = ref.watch(restaurantMenuProvider(widget.locationId));
    final cart = ref.watch(cartProvider).valueOrNull;
    final showCartBar = cart != null && !cart.isEmpty && cart.location?.id == widget.locationId;

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      bottomNavigationBar: showCartBar ? CartSummaryBar(cart: cart) : null,
      body: menu.when(
        skipLoadingOnReload: true,
        loading: () => ListView(
          padding: EdgeInsets.zero,
          children: const [RestaurantHero(card: ShimmerCard())],
        ),
        error: (error, _) => ListView(
          padding: EdgeInsets.zero,
          children: [
            const RestaurantHero(card: SizedBox(height: AmansiSpacing.xl)),
            ErrorRetryView(
              error: error,
              onRetry: () => ref.invalidate(restaurantMenuProvider(widget.locationId)),
            ),
          ],
        ),
        data: (data) => _content(context, l10n, data),
      ),
    );
  }

  Widget _content(BuildContext context, AppLocalizations l10n, RestaurantMenuDto menu) {
    final sections = _sections(menu, l10n);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        RestaurantHero(
          coverImageUrl: menu.location.businessCoverImageUrl,
          actions: RestaurantHeroActions(
            onFavorite: _showComingSoon,
            onChat: _showComingSoon,
            onShare: () => _share(menu.location),
          ),
          card: RestaurantHeader(location: menu.location),
        ),
        Padding(
          padding: const EdgeInsets.all(AmansiSpacing.m),
          child: AmansiTabBar(
            labels: [
              l10n.restaurantTabMenu,
              _reviewsLabel(l10n, menu.location),
              l10n.restaurantTabInfo,
              l10n.restaurantTabBook,
            ],
            selectedIndex: _tab.index,
            onChanged: (index) => setState(() => _tab = _RestaurantTab.values[index]),
          ),
        ),
        ...switch (_tab) {
          _RestaurantTab.menu => _menuTab(context, l10n, menu.location, sections),
          _RestaurantTab.reviews => [ReviewsView(locationId: widget.locationId)],
          _RestaurantTab.info => [RestaurantInfoTab(location: menu.location)],
          _RestaurantTab.book => [BookingTab(locationId: widget.locationId, menu: menu)],
        },
      ],
    );
  }

  String _reviewsLabel(AppLocalizations l10n, StorefrontLocationDto location) {
    final rating = location.rating;
    return rating == null ? l10n.restaurantTabReviews : l10n.restaurantTabReviewsCount(rating.count);
  }

  List<Widget> _menuTab(
    BuildContext context,
    AppLocalizations l10n,
    StorefrontLocationDto location,
    List<_MenuSection> sections,
  ) {
    final localeName = Localizations.localeOf(context).languageCode;
    final selectedId = _selectedSectionId ?? (sections.isEmpty ? null : sections.first.id);
    return [
      if (sections.length > 1)
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.xs),
            itemCount: sections.length,
            separatorBuilder: (_, _) => const SizedBox(width: AmansiSpacing.s),
            itemBuilder: (_, index) => AmansiChip(
              label: sections[index].title,
              selected: sections[index].id == selectedId,
              onPressed: () => _scrollTo(sections[index].id),
            ),
          ),
        ),
      if (sections.isEmpty) _emptyMessage(l10n.menuEmptyMessage),
      for (final section in sections)
        Column(
          key: _keyFor(section.id),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.m, AmansiSpacing.xs),
              child: Text(section.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
            for (final product in section.products)
              MenuProductTile(
                product: product,
                localeName: localeName,
                onTap: location.canOrder
                    ? () => showItemSheet(context: context, locationId: widget.locationId, product: product)
                    : null,
              ),
          ],
        ),
    ];
  }

  Widget _emptyMessage(String message) => Padding(
        padding: const EdgeInsets.all(AmansiSpacing.l),
        child: Center(child: Text(message, style: const TextStyle(color: AmansiColors.textMuted))),
      );
}

class _MenuSection {
  const _MenuSection({required this.id, required this.title, required this.products});

  final String id;
  final String title;
  final List<MenuProductDto> products;
}
