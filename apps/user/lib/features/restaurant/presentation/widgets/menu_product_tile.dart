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

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final imageUrl = product.firstImageUrl;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: AmansiTappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m, vertical: AmansiSpacing.s),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (product.description != null) ...[
                      const SizedBox(height: AmansiSpacing.xs),
                      Text(
                        product.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      product.price.format(localeName),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              if (imageUrl != null) ...[
                const SizedBox(width: AmansiSpacing.m),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(imageUrl, width: 72, height: 72, fit: BoxFit.cover),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
