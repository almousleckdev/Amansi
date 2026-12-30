import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/paged_list_view.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import '../formatting/order_status_label.dart';
import '../providers/order_history_provider.dart';
import '../widgets/closed_orders_card.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    String describe(VendorOrder order) =>
        '${orderStatusLabel(l10n, order.status)}, ${amansiMomentLabel(context, order.closedAt ?? order.receivedAt, now)}';
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.historyTitle),
      body: PagedListView(
        list: ref.watch(orderHistoryProvider),
        onRetry: () => ref.invalidate(orderHistoryProvider),
        onRefresh: () => ref.refresh(orderHistoryProvider.future),
        onLoadMore: () => unawaited(ref.read(orderHistoryProvider.notifier).loadMore()),
        empty: AmansiEmptyState(
          icon: AmansiIcons.history,
          title: l10n.historyEmptyTitle,
          message: l10n.historyEmptyMessage,
        ),
        builder: (orders) => [ClosedOrdersCard(orders: orders, subtitleOf: describe)],
      ),
    );
  }
}
