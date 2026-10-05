import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/restaurant_menu_dto.dart';

class MenuProductTile extends StatelessWidget {
  const MenuProductTile({
    super.key,
    required this.product,
    required this.localeName,
    required this.onTap,
  });

  static const _imageSize = 88.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AmansiColors.surfaceMuted),
        ),
        child: AmansiTappable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                      if (product.description != null) ...[
                        const SizedBox(height: AmansiSpacing.xs),
                        Text(
                          product.description!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: AmansiSpacing.s),
                      Text(
                        product.price.format(localeName),
                        style: const TextStyle(
                          color: AmansiColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AmansiSpacing.m),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AmansiImageTile(url: product.firstImageUrl, size: _imageSize),
                    Positioned(right: -AmansiSpacing.s, bottom: -AmansiSpacing.s, child: AmansiAddButton(onPressed: onTap)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
