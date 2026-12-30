import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../reviews/data/rating_summary_dto.dart';
import '../../data/menu_product_dto.dart';
import 'item_sheet_badge.dart';

class ItemSummaryCard extends StatelessWidget {
  const ItemSummaryCard({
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
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.price.format(localeName),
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
            const AmansiDivider(),
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            Text(description, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5)),
          ],
        ],
      ),
    );
  }
}
