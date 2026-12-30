import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/page_tabs.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../restaurant/presentation/providers/has_several_locations_provider.dart';
import '../../data/review_filter.dart';
import '../providers/rating_summary_provider.dart';
import '../providers/review_list_providers.dart';
import '../refresh_reviews.dart';
import '../review_filter_words.dart';
import '../widgets/vendor_review_card.dart';

class ReviewsScreen extends ConsumerStatefulWidget {
  const ReviewsScreen({super.key});

  @override
  ConsumerState<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends ConsumerState<ReviewsScreen> {
  ReviewFilter _filter = ReviewFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = reviewListProviders[_filter]!;
    final summary = ref.watch(ratingSummaryProvider).valueOrNull;
    final canRespond = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.reviewRespond) ?? false),
    );
    final severalLocations = ref.watch(hasSeveralLocationsProvider);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.reviewsTitle),
      body: Column(
        children: [
          PageTabs(
            labels: [for (final filter in ReviewFilter.values) filter.label(l10n)],
            selectedIndex: _filter.index,
            onChanged: (index) => setState(() => _filter = ReviewFilter.values[index]),
          ),
          Expanded(
            child: PagedListView(
              key: ValueKey(_filter),
              list: ref.watch(provider),
              onRetry: () => ref.invalidate(provider),
              onRefresh: () => refreshReviews(ref),
              onLoadMore: () => unawaited(ref.read(provider.notifier).loadMore()),
              header: summary == null || summary.count == 0 || _filter != ReviewFilter.all
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                      child: ReviewSummaryCard(summary: summary),
                    ),
              empty: AmansiEmptyState(
                icon: AmansiIcons.star,
                title: l10n.noReviewsTitle,
                message: l10n.noReviewsMessage,
              ),
              builder: (reviews) => [
                for (final entry in reviews)
                  Padding(
                    key: ValueKey(entry.review.id),
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
                    child: VendorReviewCard(
                      entry: entry,
                      list: ref.read(provider.notifier),
                      canRespond: canRespond,
                      place: severalLocations ? entry.locationName : null,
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
