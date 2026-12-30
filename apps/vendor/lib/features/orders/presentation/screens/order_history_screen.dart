import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_retry.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_status_label.dart';
import '../providers/order_history_provider.dart';
import '../widgets/closed_orders_card.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  static const _loadBefore = 240.0;

  bool _loadWhenNearTheEnd(ScrollNotification notification, WidgetRef ref) {
    if (notification.metrics.extentAfter < _loadBefore) ref.read(orderHistoryProvider.notifier).loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    String describe(VendorOrder order) =>
        '${orderStatusLabel(l10n, order.status)}, ${amansiMomentLabel(context, order.closedAt ?? order.receivedAt, now)}';
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.historyTitle),
      body: ref
          .watch(orderHistoryProvider)
          .when(
            skipLoadingOnRefresh: true,
            loading: () => const ShimmerListView(),
            error: (error, _) => ApiErrorRetry(error: error, onRetry: () => ref.invalidate(orderHistoryProvider)),
            data: (history) => NotificationListener<ScrollNotification>(
              onNotification: (notification) => _loadWhenNearTheEnd(notification, ref),
              child: AmansiRefreshableList(
                onRefresh: () => ref.refresh(orderHistoryProvider.future),
                padding: const EdgeInsets.all(AmansiSpacing.m),
                children: [
                  if (history.orders.isEmpty)
                    AmansiEmptyState(
                      icon: AmansiIcons.history,
                      title: l10n.historyEmptyTitle,
                      message: l10n.historyEmptyMessage,
                    )
                  else
                    ClosedOrdersCard(orders: history.orders, subtitleOf: describe),
                  if (history.loadingMore) const Center(child: ShimmerCircle(diameter: 18)),
                ],
              ),
            ),
          ),
    );
  }
}
