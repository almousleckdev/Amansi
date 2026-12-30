import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/my_reviews_provider.dart';
import '../widgets/my_review_card.dart';

class MyReviewsScreen extends ConsumerWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.myReviewsTitle),
      body: ref
          .watch(myReviewsProvider)
          .whenKeepingData(
            loading: () => const ShimmerListView(),
            error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(myReviewsProvider)),
            data: (reviews) {
              if (reviews.isEmpty) {
                return Center(
                  child: AmansiEmptyState(
                    icon: AmansiIcons.orders,
                    title: l10n.myReviewsEmpty,
                    message: l10n.myReviewsEmptyMessage,
                  ),
                );
              }
              final now = DateTime.now();
              return AmansiRefreshableList(
                onRefresh: () => refreshOrExplain(context, () async {
                  ref.invalidate(myReviewsProvider);
                  await ref.read(myReviewsProvider.future);
                }),
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  for (final review in reviews)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                      child: MyReviewCard(review: review, now: now),
                    ),
                ],
              );
            },
          ),
    );
  }
}
