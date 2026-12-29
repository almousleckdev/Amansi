import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/review_filter.dart';
import '../providers/location_reviews_provider.dart';
import '../screens/restaurant_reviews_screen.dart';
import 'review_card.dart';

class RestaurantReviewsPreview extends ConsumerWidget {
  const RestaurantReviewsPreview({super.key, required this.locationId});

  static const _shown = 2;

  final String locationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (locationId: locationId, filter: ReviewFilter.all);
    final reviews = ref.watch(locationReviewsProvider(query)).valueOrNull?.items ?? const [];
    if (reviews.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    return Padding(
      padding: const EdgeInsets.only(top: AmansiSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.restaurantReviewsTitle,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              AmansiTextButton(
                label: l10n.seeAllReviewsAction,
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute<void>(builder: (_) => RestaurantReviewsScreen(locationId: locationId))),
              ),
            ],
          ),
          for (final review in reviews.take(_shown))
            Padding(
              padding: const EdgeInsets.only(top: AmansiSpacing.s),
              child: ReviewCard(review: review, now: now),
            ),
        ],
      ),
    );
  }
}
