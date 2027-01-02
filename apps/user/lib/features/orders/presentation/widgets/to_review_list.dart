import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../actions/review_action.dart';
import '../providers/order_history_provider.dart';
import '../providers/to_review_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'swipeable_order_card.dart';
import 'visit_to_review_card.dart';

class ToReviewList extends ConsumerWidget {
  const ToReviewList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(toReviewProvider)
        .whenKeepingData(
          loading: () => const ShimmerListView(),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
          data: (waiting) {
            if (waiting.isEmpty) {
              return Center(
                child: AmansiEmptyState(icon: AmansiIcons.orders, title: l10n.ordersToReviewEmpty),
              );
            }
            return AmansiRefreshableList(
              onRefresh: () => refreshOrExplain(context, () async {
                ref.invalidate(orderHistoryProvider);
                ref.invalidate(toReviewProvider);
                await ref.read(toReviewProvider.future);
              }),
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                for (final visit in waiting.visits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                    child: VisitToReviewCard(
                      key: ValueKey(visit.id),
                      visit: visit,
                      onReview: () => unawaited(reviewVisit(context, ref, visit)),
                    ),
                  ),
                for (final order in waiting.orders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AmansiSpacing.s + AmansiSpacing.xs),
                    child: SwipeableOrderCard(
                      order: order,
                      onOpen: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => OrderTrackingScreen(orderId: order.id))),
                      actions: [
                        AmansiButton(
                          label: l10n.reviewAction,
                          compact: true,
                          onPressed: () async {
                            await reviewOrder(context, ref, order, hasRider: true);
                            ref.invalidate(toReviewProvider);
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        );
  }
}
