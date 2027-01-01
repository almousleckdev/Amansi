import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/menu_product_dto.dart';

class MoreFromVendorRow extends StatelessWidget {
  const MoreFromVendorRow({super.key, required this.products, required this.localeName, this.onProductTap});

  static const maxItems = 6;
  static const _cardWidth = 108.0;
  static const _imageHeight = 74.0;

  final List<MenuProductDto> products;
  final String localeName;
  final void Function(MenuProductDto product)? onProductTap;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();
    final shown = products.take(maxItems).toList();
    final rowHeight = MediaQuery.textScalerOf(context).scale(_imageHeight + AmansiSpacing.m + 80);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).moreFromVendorHeading,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AmansiSpacing.s),
        SizedBox(
          height: rowHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: shown.length,
            separatorBuilder: (_, _) => const SizedBox(width: AmansiSpacing.s),
            itemBuilder: (_, index) {
              final product = shown[index];
              return SizedBox(
                width: _cardWidth,
                child: AmansiTappable(
                  onTap: onProductTap == null ? null : () => onProductTap!(product),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AmansiImageTile(url: product.firstImageUrl, size: _cardWidth, borderRadius: 14),
                      const SizedBox(height: AmansiSpacing.xs),
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        product.currentPrice.format(localeName),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AmansiColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
