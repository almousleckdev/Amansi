import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';

class MenuProductTile extends StatelessWidget {
  const MenuProductTile({super.key, required this.product, required this.localeName, required this.onTap});

  static const _imageSize = 64.0;
  static const _imageRadius = 10.0;
  static const _addButtonSize = 26.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final description = product.description;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: AmansiTappable(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.s + 4, vertical: AmansiSpacing.s + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AmansiImageTile(url: product.firstImageUrl, size: _imageSize, borderRadius: _imageRadius),
              const SizedBox(width: AmansiSpacing.s + 2),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _imageSize),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 11.5, height: 1.25),
                        ),
                      ],
                      const SizedBox(height: AmansiSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                product.price.format(localeName),
                                maxLines: 1,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ),
                          AmansiAddButton(onPressed: onTap, diameter: _addButtonSize, iconSize: 16, outlined: true),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
