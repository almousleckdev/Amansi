import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/review_dto.dart';
import '../relative_time.dart';
import 'review_photo_strip.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, required this.now, this.onReport});

  final ReviewDto review;
  final DateTime now;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final comment = review.comment;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.surfaceMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Reviewer(name: review.reviewerName, avatarUrl: review.reviewerAvatarUrl),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: AmansiSpacing.xs),
                    AmansiStarRating(value: review.rating, size: 14),
                  ],
                ),
              ),
              Text(
                describeRelativeTime(l10n, review.createdAt, now),
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          if (comment != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Text(comment),
          ],
          if (review.imageUrls.isNotEmpty) ...[
            const SizedBox(height: AmansiSpacing.s),
            ReviewPhotoStrip(urls: review.imageUrls),
          ],
          if (review.reply != null) ...[
            const SizedBox(height: AmansiSpacing.s),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AmansiSpacing.s + AmansiSpacing.xs),
              decoration: BoxDecoration(
                color: AmansiColors.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.reviewReplyTitle,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AmansiColors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(review.reply!.body, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
          if (onReport != null) ...[
            const SizedBox(height: AmansiSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AmansiTextButton(label: l10n.reviewReportAction, onPressed: onReport!),
            ),
          ],
        ],
      ),
    );
  }
}

class _Reviewer extends StatelessWidget {
  const _Reviewer({required this.name, required this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    if (avatarUrl != null) return AmansiAvatar(imageUrl: avatarUrl, size: 44, backgroundColor: AmansiColors.surfaceMuted);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AmansiColors.primary.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Text(
        name.characters.first.toUpperCase(),
        style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w600, fontSize: 15),
      ),
    );
  }
}
