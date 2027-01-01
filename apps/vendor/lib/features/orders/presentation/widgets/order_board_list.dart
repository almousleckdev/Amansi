import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../table_service/data/table_ticket.dart';
import '../../../table_service/presentation/widgets/table_ticket_card.dart';
import '../../data/vendor_order.dart';
import '../providers/order_board.dart';
import 'day_summary_card.dart';
import 'delivered_today_section.dart';
import 'nothing_ready_card.dart';
import 'order_ticket.dart';
import 'orders_tab.dart';

class OrderBoardList extends StatelessWidget {
  const OrderBoardList({
    super.key,
    required this.board,
    required this.tab,
    required this.onRefresh,
    required this.onOpenKitchen,
  });

  final OrderBoard board;
  final OrdersTab tab;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenKitchen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orders = tab.ordersOf(board);
    return AmansiRefreshableList(
      key: ValueKey(tab),
      onRefresh: onRefresh,
      padding: const EdgeInsets.all(AmansiSpacing.m),
      children: [
        if (tab == OrdersTab.ready && orders.isEmpty) ...[
          NothingReadyCard(inKitchen: board.kitchen.length, onOpenKitchen: onOpenKitchen),
          const SizedBox(height: AmansiSpacing.m),
        ] else if (orders.isEmpty)
          AmansiEmptyState(icon: AmansiIcons.orders, title: tab.emptyTitle(l10n), message: tab.emptyMessage(l10n)),
        for (final order in orders)
          Padding(
            key: ValueKey(order.id),
            padding: const EdgeInsets.only(bottom: AmansiSpacing.m),
            child: switch (order) {
              final VendorOrder delivery => OrderTicket(order: delivery, showLocation: board.hasSeveralLocations),
              final TableTicket ticket => TableTicketCard(ticket: ticket, showLocation: board.hasSeveralLocations),
              _ => null,
            },
          ),
        if (tab == OrdersTab.ready) ...[
          const DaySummaryCard(),
          const SizedBox(height: AmansiSpacing.m),
          const DeliveredTodaySection(),
        ],
      ],
    );
  }
}
