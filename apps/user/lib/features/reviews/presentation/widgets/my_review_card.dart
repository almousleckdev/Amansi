import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_review_dto.dart';
import '../relative_time.dart';
import 'my_review_rider_section.dart';
import 'review_photo_strip.dart';

class MyReviewCard extends StatelessWidget {
  const MyReviewCard({super.key, required this.review, required this.now});

  final OrderReviewDto review;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = review.comment;
    final createdAt = review.createdAt;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AmansiAvatar(
                imageUrl: review.restaurantLogoUrl,
                size: 44,
                backgroundColor: AmansiColors.surfaceMuted,
                placeholder: AmansiIcons.restaurant,
              ),
              const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.restaurantName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: AmansiSpacing.xs),
                    AmansiStarRating(value: review.rating, size: 14),
                  ],
                ),
              ),
              if (createdAt != null)
                Text(
                  describeRelativeTime(l10n, createdAt, now),
                  style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
                ),
            ],
          ),
          if (comment != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(comment, style: const TextStyle(fontSize: 14)),
          ],
          if (review.imageUrls.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            ReviewPhotoStrip(urls: review.imageUrls),
          ],
          if (review.driverRating != null) ...[
            const SizedBox(height: AmansiSpacing.m),
            const AmansiDivider(),
            const SizedBox(height: AmansiSpacing.m),
            MyReviewRiderSection(review: review),
          ],
        ],
      ),
    );
  }
}
