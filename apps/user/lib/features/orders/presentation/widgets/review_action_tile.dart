import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../actions/review_action.dart';
import '../providers/order_review_provider.dart';

class ReviewActionTile extends ConsumerWidget {
  const ReviewActionTile({super.key, required this.order, required this.hasRider});

  final OrderDto order;
  final bool hasRider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final review = ref.watch(orderReviewProvider(order.id));
    if (review.isLoading) return const SizedBox.shrink();
    if (review.valueOrNull != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AmansiStarRating(value: review.requireValue!.rating, size: 18),
          const SizedBox(width: AmansiSpacing.s),
          Text(l10n.reviewedLabel, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
        ],
      );
    }
    return AmansiButton(
      label: l10n.reviewAction,
      secondary: true,
      onPressed: () => reviewOrder(context, ref, order, hasRider: hasRider),
    );
  }
}
