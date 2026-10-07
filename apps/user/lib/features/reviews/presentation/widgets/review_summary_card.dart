import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/rating_summary_dto.dart';

class ReviewSummaryCard extends StatelessWidget {
  const ReviewSummaryCard({super.key, required this.summary});

  final RatingSummaryDto summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.surfaceMuted),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                summary.average.toStringAsFixed(1),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
              ),
              AmansiStarRating(value: summary.average.round()),
              const SizedBox(height: AmansiSpacing.xs),
              Text(
                l10n.reviewCountLabel(summary.count),
                style: const TextStyle(color: AmansiColors.textMuted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(width: AmansiSpacing.l),
          Expanded(
            child: Column(
              children: [
                for (var stars = 5; stars >= 1; stars--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(width: 14, child: Text('$stars', style: const TextStyle(fontSize: 12))),
                        const SizedBox(width: AmansiSpacing.s),
                        Expanded(child: AmansiDistributionBar(fraction: summary.shareOf(stars))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
