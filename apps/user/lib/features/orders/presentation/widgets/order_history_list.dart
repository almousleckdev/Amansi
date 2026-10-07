import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell_providers.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../actions/reorder_action.dart';
import '../providers/order_history_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'swipeable_order_card.dart';
import 'orders_empty_view.dart';

class OrderHistoryList extends ConsumerWidget {
  const OrderHistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(orderHistoryProvider);
    return history.when(
      loading: () => const Padding(padding: EdgeInsets.all(AmansiSpacing.m), child: ShimmerCard()),
      error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
      data: (page) {
        final orders = page.items.where((order) => order.status != OrderStatus.pendingPayment).toList();
        if (orders.isEmpty) {
          return Center(
            child: OrdersEmptyView(
              title: l10n.ordersEmptyTitle,
              message: l10n.ordersEmptyMessage,
              actionLabel: l10n.ordersEmptyAction,
              onAction: () => ref.read(shellTabProvider.notifier).state = ShellTab.home,
            ),
          );
        }
        return AmansiRefreshableList(
          onRefresh: () async {
            ref.invalidate(orderHistoryProvider);
            await ref.read(orderHistoryProvider.future);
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
                  actions: [
                    AmansiButton(
                      label: l10n.orderAgainAction,
                      onPressed: () => reorderOrder(context, ref, order),
                      secondary: true,
                      compact: true,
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
