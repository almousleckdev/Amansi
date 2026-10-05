import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/review_dtos.dart';
import '../relative_time.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, required this.now});

  final ReviewDto review;
  final DateTime now;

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
              _Initial(name: review.reviewerName),
              const SizedBox(width: AmansiSpacing.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w700)),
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
        ],
      ),
    );
  }
}

class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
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
        style: const TextStyle(color: AmansiColors.primary, fontWeight: FontWeight.w700, fontSize: 16),
      ),
    );
  }
}
