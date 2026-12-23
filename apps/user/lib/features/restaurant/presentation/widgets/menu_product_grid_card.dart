import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/menu_product_dto.dart';

class MenuProductGridCard extends StatelessWidget {
  const MenuProductGridCard({super.key, required this.product, required this.localeName, required this.onTap});

  static const _addButtonSize = 26.0;
  static const _cardRadius = 18.0;
  static const _imageHeight = 120.0;

  final MenuProductDto product;
  final String localeName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final description = product.description;
    final url = product.firstImageUrl;
    final fallback = Container(
      color: AmansiColors.surfaceMuted,
      alignment: Alignment.center,
      child: const AmansiIcon(AmansiIcons.storefront, color: AmansiColors.textMuted),
    );

    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: AmansiTappable(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AmansiColors.surface,
            borderRadius: BorderRadius.circular(_cardRadius),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_cardRadius)),
                child: SizedBox(
                  height: _imageHeight,
                  width: double.infinity,
                  child: url == null
                      ? fallback
                      : LayoutBuilder(
                          builder: (context, constraints) => Image.network(
                            url,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            cacheWidth: (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context)).round(),
                            errorBuilder: (_, _, _) => fallback,
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AmansiSpacing.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        AmansiAddButton(onPressed: onTap, diameter: _addButtonSize, iconSize: 16, outlined: true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
