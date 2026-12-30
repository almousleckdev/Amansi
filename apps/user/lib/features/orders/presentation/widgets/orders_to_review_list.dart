import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../actions/review_action.dart';
import '../providers/order_history_provider.dart';
import '../providers/orders_to_review_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'swipeable_order_card.dart';

class OrdersToReviewList extends ConsumerWidget {
  const OrdersToReviewList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(ordersToReviewProvider)
        .whenKeepingData(
          loading: () => const ShimmerListView(),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
          data: (orders) {
            if (orders.isEmpty) {
              return Center(
                child: AmansiEmptyState(icon: AmansiIcons.orders, title: l10n.ordersToReviewEmpty),
              );
            }
            return AmansiRefreshableList(
              onRefresh: () => refreshOrExplain(context, () async {
                ref.invalidate(orderHistoryProvider);
                ref.invalidate(ordersToReviewProvider);
                await ref.read(ordersToReviewProvider.future);
              }),
              padding: const EdgeInsets.all(AmansiSpacing.m),
              children: [
                for (final order in orders)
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
                            ref.invalidate(ordersToReviewProvider);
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
