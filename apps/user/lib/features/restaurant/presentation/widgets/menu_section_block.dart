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
    this.productIdsInCart = const {},
  });

  final MenuSection section;
  final String localeName;
  final ValueChanged<MenuProductDto>? onProductTap;
  final Widget Function(MenuProductDto product)? productActionBuilder;
  final Set<String> productIdsInCart;

  @override
  Widget build(BuildContext context) {
    final tap = onProductTap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AmansiSpacing.s + 4,
              AmansiSpacing.m - 4,
              AmansiSpacing.s + 4,
              AmansiSpacing.xs,
            ),
            child: Text(section.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ),
        for (final product in section.products)
          Padding(
            padding: const EdgeInsets.fromLTRB(AmansiSpacing.s + 4, 0, AmansiSpacing.s + 4, AmansiSpacing.s),
            child: MenuProductTile(
              product: product,
              localeName: localeName,
              onTap: tap == null ? null : () => tap(product),
              action: productActionBuilder?.call(product),
              inCart: productIdsInCart.contains(product.id),
            ),
          ),
      ],
    );
  }
}
