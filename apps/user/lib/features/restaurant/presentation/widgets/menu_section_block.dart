import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';
import 'menu_product_tile.dart';
import 'menu_section.dart';

class MenuSectionBlock extends StatelessWidget {
  const MenuSectionBlock({
    super.key,
    required this.section,
    required this.localeName,
    required this.onProductTap,
    this.productActionBuilder,
    this.quantitiesInCart = const {},
  });

  static const _side = AmansiSpacing.s + 2;

  final MenuSection section;
  final String localeName;
  final ValueChanged<MenuProductDto>? onProductTap;
  final Widget Function(MenuProductDto product)? productActionBuilder;
  final Map<String, int> quantitiesInCart;

  @override
  Widget build(BuildContext context) {
    final tap = onProductTap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(_side, AmansiSpacing.m - 4, _side, AmansiSpacing.s),
            child: Text(section.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
        for (final product in section.products)
          Padding(
            padding: const EdgeInsets.fromLTRB(_side, 0, _side, AmansiSpacing.m),
            child: MenuProductTile(
              product: product,
              localeName: localeName,
              onTap: tap == null ? null : () => tap(product),
              action: productActionBuilder?.call(product),
              inCart: quantitiesInCart.containsKey(product.id),
            ),
          ),
      ],
    );
  }
}
