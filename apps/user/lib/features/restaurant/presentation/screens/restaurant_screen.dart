import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../data/restaurant_menu_dto.dart';
import '../providers/restaurant_menu_provider.dart';
import '../widgets/cart_summary_bar.dart';
import '../widgets/item_sheet.dart';
import '../widgets/menu_product_tile.dart';
import '../widgets/restaurant_header.dart';

class RestaurantScreen extends ConsumerWidget {
  const RestaurantScreen({super.key, required this.locationId, required this.title});

  final String locationId;
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(restaurantMenuProvider(locationId));
    final cart = ref.watch(cartProvider).valueOrNull;
    final showCartBar = cart != null && !cart.isEmpty && cart.location?.id == locationId;

    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: title),
      bottomNavigationBar: showCartBar ? CartSummaryBar(cart: cart) : null,
      body: menu.when(
        loading: () => const ShimmerListView(),
        error: (error, _) => ErrorRetryView(
          error: error,
          onRetry: () => ref.invalidate(restaurantMenuProvider(locationId)),
        ),
        data: (data) => _MenuBody(locationId: locationId, menu: data),
      ),
    );
  }
}

class _MenuBody extends StatefulWidget {
  const _MenuBody({required this.locationId, required this.menu});

  final String locationId;
  final RestaurantMenuDto menu;

  @override
  State<_MenuBody> createState() => _MenuBodyState();
}

class _MenuBodyState extends State<_MenuBody> {
  final Map<String, GlobalKey> _sectionKeys = {};

  GlobalKey _keyFor(String sectionId) => _sectionKeys.putIfAbsent(sectionId, GlobalKey.new);

  void _scrollTo(String sectionId) {
    final sectionContext = _keyFor(sectionId).currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(sectionContext, duration: const Duration(milliseconds: 250));
  }

  List<_MenuSection> _sections(AppLocalizations l10n) => [
        for (final group in widget.menu.menuGroups)
          if (group.products.isNotEmpty)
            _MenuSection(id: group.id, title: group.name, products: group.products),
        if (widget.menu.uncategorized.isNotEmpty)
          _MenuSection(
            id: _uncategorizedId,
            title: l10n.uncategorizedGroupTitle,
            products: widget.menu.uncategorized,
          ),
      ];

  static const _uncategorizedId = 'uncategorized';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final sections = _sections(l10n);
    final location = widget.menu.location;

    return Column(
      children: [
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
                onPressed: () => _scrollTo(sections[index].id),
              ),
            ),
          ),
        Expanded(
          child: ListView(
            children: [
              RestaurantHeader(location: location),
              if (sections.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  child: Text(l10n.menuEmptyMessage),
                ),
              for (final section in sections)
                Column(
                  key: _keyFor(section.id),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AmansiSpacing.m,
                        AmansiSpacing.m,
                        AmansiSpacing.m,
                        AmansiSpacing.xs,
                      ),
                      child: Text(
                        section.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (final product in section.products)
                      MenuProductTile(
                        product: product,
                        localeName: localeName,
                        onTap: location.canOrder
                            ? () => showItemSheet(
                                  context: context,
                                  locationId: widget.locationId,
                                  product: product,
                                )
                            : null,
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuSection {
  const _MenuSection({required this.id, required this.title, required this.products});

  final String id;
  final String title;
  final List<MenuProductDto> products;
}
