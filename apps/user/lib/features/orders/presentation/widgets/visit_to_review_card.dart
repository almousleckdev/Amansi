import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/visit_to_review.dart';

class VisitToReviewCard extends StatelessWidget {
  const VisitToReviewCard({super.key, required this.visit, required this.onReview});

  final VisitToReview visit;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AmansiSpacing.m,
        children: [
          Row(
            children: [
              AmansiAvatar(
                imageUrl: visit.restaurantLogoUrl,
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
                      visit.restaurantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${ReviewStrings.of(context).kind(ReviewKind.onSite)}, '
                      '${DateFormat.yMMMd(l10n.localeName).format(visit.endedAt.toLocal())}',
                      style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AmansiButton(label: l10n.reviewAction, compact: true, onPressed: onReview),
        ],
      ),
    );
  }
}
