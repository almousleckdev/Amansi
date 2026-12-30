import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/review_filter.dart';
import '../actions/report_review_action.dart';
import '../providers/location_reviews_provider.dart';

class ReviewsView extends ConsumerStatefulWidget {
  const ReviewsView({super.key, required this.locationId});

  final String locationId;

  @override
  ConsumerState<ReviewsView> createState() => _ReviewsViewState();
}

class _ReviewsViewState extends ConsumerState<ReviewsView> {
  ReviewFilter _filter = ReviewFilter.all;

  String _label(AppLocalizations l10n, ReviewFilter filter) => switch (filter) {
    ReviewFilter.all => l10n.reviewFilterAll,
    ReviewFilter.recent => l10n.reviewFilterRecent,
    ReviewFilter.positive => l10n.reviewFilterPositive,
    ReviewFilter.negative => l10n.reviewFilterNegative,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = (locationId: widget.locationId, filter: _filter);
    final reviews = ref.watch(locationReviewsProvider(query));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AmansiSpacing.m),
      child: reviews.when(
        loading: () => const Column(children: [ShimmerCard(), ShimmerCard()]),
        error: (error, _) =>
            ErrorRetryView(error: error, onRetry: () => ref.invalidate(locationReviewsProvider(query))),
        data: (data) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReviewSummaryCard(summary: data.summary),
            const SizedBox(height: AmansiSpacing.m),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ReviewFilter.values.length,
                separatorBuilder: (_, _) => const SizedBox(width: AmansiSpacing.s),
                itemBuilder: (_, index) {
                  final filter = ReviewFilter.values[index];
                  return AmansiChip(
                    label: _label(l10n, filter),
                    selected: filter == _filter,
                    onPressed: () => setState(() => _filter = filter),
                  );
                },
              ),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(l10n.recentReviewsTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: AmansiSpacing.s),
            if (data.items.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AmansiSpacing.l),
                child: Center(
                  child: Text(l10n.reviewsEmptyMessage, style: const TextStyle(color: AmansiColors.textMuted)),
                ),
              ),
            for (final review in data.items)
              Padding(
                padding: const EdgeInsets.only(bottom: AmansiSpacing.s),
                child: ReviewCard(
                  review: review,
                  now: DateTime.now(),
                  actions: [
                    AmansiTextButton(
                      label: ReviewStrings.of(context).reportAction,
                      onPressed: () => reportReview(context, ref, review.id),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
