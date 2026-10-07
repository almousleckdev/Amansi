import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_review_dto.dart';

class MyReviewRiderSection extends StatelessWidget {
  const MyReviewRiderSection({super.key, required this.review});

  final OrderReviewDto review;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = review.driverComment;
    final rating = review.driverRating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AmansiAvatar(
              imageUrl: review.driverPhotoUrl,
              size: 36,
              backgroundColor: AmansiColors.surfaceMuted,
              placeholder: AmansiIcons.rider,
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.driverName ?? l10n.myReviewsRiderLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  if (rating != null) ...[
                    const SizedBox(height: AmansiSpacing.xs),
                    AmansiStarRating(value: rating, size: 13),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (comment != null) ...[
          const SizedBox(height: AmansiSpacing.s),
          Text(comment, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
        ],
      ],
    );
  }
}
