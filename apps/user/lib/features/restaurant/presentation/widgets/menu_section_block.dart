import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';
import 'menu_product_grid_card.dart';
import 'menu_section.dart';

class MenuSectionBlock extends StatelessWidget {
  const MenuSectionBlock({super.key, required this.section, required this.localeName, required this.onProductTap});

  final MenuSection section;
  final String localeName;
  final ValueChanged<MenuProductDto>? onProductTap;

  static const _baseMainAxisExtent = 238.0;

  @override
  Widget build(BuildContext context) {
    final tap = onProductTap;
    final mainAxisExtent = MediaQuery.textScalerOf(context).scale(_baseMainAxisExtent);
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + 4),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: section.products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AmansiSpacing.s,
              mainAxisSpacing: AmansiSpacing.s,
              mainAxisExtent: mainAxisExtent,
            ),
            itemBuilder: (context, index) {
              final product = section.products[index];
              return MenuProductGridCard(
                product: product,
                localeName: localeName,
                onTap: tap == null ? null : () => tap(product),
              );
            },
          ),
        ),
      ],
    );
  }
}
