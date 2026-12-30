import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/shell_providers.dart';
import '../../../../core/widgets/async_value_when_keeping_data.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/refresh_or_explain.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../providers/order_history_provider.dart';
import '../screens/order_tracking_screen.dart';
import 'order_history_actions.dart';
import 'swipeable_order_card.dart';

class OrderHistoryList extends ConsumerWidget {
  const OrderHistoryList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(orderHistoryProvider);
    return history.whenKeepingData(
      loading: () => const ShimmerListView(),
      error: (error, _) => ErrorRetryView(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
      data: (page) {
        final orders = page.items.where((order) => order.status != OrderStatus.pendingPayment).toList();
        if (orders.isEmpty) {
          return Center(
            child: AmansiEmptyState(
              icon: AmansiIcons.orders,
              title: l10n.ordersEmptyTitle,
              message: l10n.ordersEmptyMessage,
              actionLabel: l10n.ordersEmptyAction,
              onAction: () => ref.read(shellTabProvider.notifier).state = ShellTab.home,
            ),
          );
        }
        return AmansiRefreshableList(
          onRefresh: () => refreshOrExplain(context, () async {
            ref.invalidate(orderHistoryProvider);
            await ref.read(orderHistoryProvider.future);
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
                  actions: [OrderHistoryActions(order: order)],
                ),
              ),
          ],
        );
      },
    );
  }
}
