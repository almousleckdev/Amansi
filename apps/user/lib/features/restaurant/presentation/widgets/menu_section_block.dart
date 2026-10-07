import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';
import 'menu_product_tile.dart';
import 'menu_section.dart';

class MenuSectionBlock extends StatelessWidget {
  const MenuSectionBlock({super.key, required this.section, required this.localeName, required this.onProductTap});

  final MenuSection section;
  final String localeName;
  final ValueChanged<MenuProductDto>? onProductTap;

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
        for (final (index, product) in section.products.indexed) ...[
          if (index > 0) const AmansiDivider(indent: AmansiSpacing.s + 4),
          MenuProductTile(product: product, localeName: localeName, onTap: tap == null ? null : () => tap(product)),
        ],
      ],
    );
  }
}
