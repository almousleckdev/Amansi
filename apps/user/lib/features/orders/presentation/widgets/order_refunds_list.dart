import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/refund_orders_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'swipeable_order_card.dart';
import 'orders_empty_view.dart';
import 'refund_status_label.dart';

class OrderRefundsList extends ConsumerWidget {
  const OrderRefundsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ref
        .watch(refundOrdersProvider)
        .when(
          loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
          error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(refundOrdersProvider)),
          data: (orders) {
            if (orders.isEmpty) return Center(child: OrdersEmptyView(title: l10n.ordersRefundsEmpty));
            return AmansiRefreshableList(
              onRefresh: () async {
                ref.invalidate(refundOrdersProvider);
                await ref.read(refundOrdersProvider.future);
              },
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
