import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../data/preview_product_dto.dart';

class RestaurantDishPreviews extends StatelessWidget {
  const RestaurantDishPreviews({super.key, required this.products, required this.localeName});

  static const perRow = 3;
  static const _gap = AmansiSpacing.s;

  final List<PreviewProductDto> products;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - _gap * (perRow - 1)) / perRow;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, product) in products.take(perRow).indexed) ...[
              if (index > 0) const SizedBox(width: _gap),
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AmansiImageTile(
                      url: product.imageUrl,
                      size: width,
                      placeholder: AmansiIcons.restaurant,
                      borderRadius: 12,
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      product.price.format(localeName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
