import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';

class MenuProductTile extends StatelessWidget {
  const MenuProductTile({
    super.key,
    required this.product,
    required this.localeName,
    required this.onTap,
    this.action,
    this.inCart = false,
  });

  static const imageSize = 88.0;
  static const addButtonSize = 32.0;
  static const _radius = 16.0;
  static const _imageRadius = 12.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;
  final Widget? action;
  final bool inCart;

  @override
  Widget build(BuildContext context) {
    final description = product.description;
    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AmansiSpacing.s + 2),
          decoration: BoxDecoration(
            color: AmansiColors.surface,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: inCart ? AmansiColors.primary : AmansiColors.shimmerBase, width: 1.2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AmansiImageTile(
                url: product.firstImageUrl,
                size: imageSize,
                placeholder: AmansiIcons.restaurant,
                borderRadius: _imageRadius,
              ),
              const SizedBox(width: AmansiSpacing.s + 2),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: imageSize),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25),
                          ),
                          if (description != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                            ),
                          ],
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: AmansiSpacing.xs),
                        child: OverflowBar(
                          alignment: MainAxisAlignment.spaceBetween,
                          overflowAlignment: OverflowBarAlignment.end,
                          overflowSpacing: AmansiSpacing.xs,
                          children: [
                            Text(
                              product.price.format(localeName),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: action ?? AmansiAddButton(onPressed: onTap, diameter: addButtonSize, iconSize: 18),
                            ),
                          ],
                        ),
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
