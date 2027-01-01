import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';
import '../../data/menu_product_dto.dart';
import 'item_sheet_badge.dart';

class ItemSummary extends StatelessWidget {
  const ItemSummary({
    super.key,
    required this.product,
    required this.localeName,
    this.vendorName,
    this.vendorLogoUrl,
    this.vendorRating,
  });

  final MenuProductDto product;
  final String localeName;
  final String? vendorName;
  final String? vendorLogoUrl;
  final RatingSummaryDto? vendorRating;

  @override
  Widget build(BuildContext context) {
    final vendorName = this.vendorName;
    final rating = vendorRating;
    final description = product.description;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: product.currentPrice.format(localeName),
            children: [
              if (product.formerPrice case final former?) ...[
                const TextSpan(text: '  '),
                TextSpan(
                  text: former.format(localeName),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AmansiColors.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AmansiColors.danger),
        ),
        const SizedBox(height: AmansiSpacing.xs),
        Text(
          product.name,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.25,
            color: AmansiColors.textPrimary,
          ),
        ),
        if (vendorName != null || rating != null) ...[
          const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
          Row(
            spacing: AmansiSpacing.s,
            children: [
              if (vendorName != null)
                Flexible(
                  child: ItemSheetBadge(
                    label: vendorName,
                    icon: vendorLogoUrl == null ? AmansiIcons.restaurant : null,
                    imageUrl: vendorLogoUrl,
                  ),
                ),
              if (rating != null)
                Flexible(
                  child: ItemSheetBadge(label: '${rating.average} (${rating.count})', icon: AmansiIcons.star),
                ),
            ],
          ),
        ],
        if (description != null) ...[
          const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
          Text(description, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5)),
        ],
      ],
    );
  }
}
