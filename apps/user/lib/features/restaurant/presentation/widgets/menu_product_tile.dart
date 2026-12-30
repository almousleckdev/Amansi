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

  static const imageSize = 96.0;
  static const addButtonSize = 28.0;
  static const _imageRadius = 10.0;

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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AmansiImageTile(
              url: product.firstImageUrl,
              size: imageSize,
              placeholder: AmansiIcons.restaurant,
              borderRadius: _imageRadius,
            ),
            const SizedBox(width: AmansiSpacing.s),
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
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                            color: inCart ? AmansiColors.messageWarning : AmansiColors.textPrimary,
                          ),
                        ),
                        if (description != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12.5),
                          ),
                        ],
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AmansiSpacing.xs),
                      child: OverflowBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        overflowSpacing: AmansiSpacing.xs,
                        children: [
                          AmansiPrice(amount: product.price.formatAmount(localeName), symbol: product.price.symbol),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child:
                                action ??
                                AmansiAddButton(accent: true, onPressed: onTap, diameter: addButtonSize, iconSize: 20),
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
    );
  }
}
