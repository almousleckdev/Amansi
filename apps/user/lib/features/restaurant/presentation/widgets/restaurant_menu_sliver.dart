import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../data/menu_product_dto.dart';
import 'empty_menu_message.dart';
import 'menu_product_tile.dart';
import 'menu_section.dart';

class RestaurantMenuSliver extends StatelessWidget {
  const RestaurantMenuSliver({
    super.key,
    required this.sections,
    required this.scrollController,
    required this.pinnedHeight,
    required this.onProductTap,
    this.productActionBuilder,
    this.quantitiesInCart = const {},
    this.restaurantIsNew = false,
    this.hintOf,
    this.readOnly = false,
  });

  final List<MenuSection> sections;
  final ScrollController scrollController;
  final double pinnedHeight;
  final ValueChanged<MenuProductDto>? onProductTap;
  final Widget Function(MenuProductDto product)? productActionBuilder;
  final Map<String, int> quantitiesInCart;
  final bool restaurantIsNew;
  final String? Function(MenuProductDto product)? hintOf;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SliverToBoxAdapter(child: EmptyMenuMessage());
    final localeName = Localizations.localeOf(context).languageCode;
    final tap = onProductTap;
    return AmansiMenuSliver(
      scrollController: scrollController,
      pinnedHeight: pinnedHeight,
      sections: [
        for (final section in sections)
          AmansiMenuSection(
            id: section.id,
            title: section.title,
            count: section.countIn(quantitiesInCart),
            tiles: [
              for (final product in section.products)
                MenuProductTile(
                  product: product,
                  localeName: localeName,
                  onTap: tap == null ? null : () => tap(product),
                  action: productActionBuilder?.call(product),
                  inCart: quantitiesInCart.containsKey(product.id),
                  restaurantIsNew: restaurantIsNew,
                  hint: hintOf?.call(product),
                  readOnly: readOnly,
                ),
            ],
          ),
      ],
    );
  }
}
