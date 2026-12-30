import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/order_history_provider.dart';
import '../providers/refund_orders_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'swipeable_order_card.dart';
import 'refund_status_label.dart';

class OrderRefundsList extends ConsumerWidget {
  const OrderRefundsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(refundOrdersProvider)
        .whenKeepingData(
          loading: () => const ShimmerListView(),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
          data: (orders) {
            if (orders.isEmpty) {
              return Center(
                child: AmansiEmptyState(icon: AmansiIcons.orders, title: l10n.ordersRefundsEmpty),
              );
            }
            return AmansiRefreshableList(
              onRefresh: () => refreshOrExplain(context, () async {
                ref.invalidate(orderHistoryProvider);
                ref.invalidate(refundOrdersProvider);
                await ref.read(refundOrdersProvider.future);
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
                      footer: RefundStatusLabel(order: order),
                    ),
                  ),
              ],
            );
          },
        );
  }
}
