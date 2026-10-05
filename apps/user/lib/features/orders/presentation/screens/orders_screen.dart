import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../widgets/order_history_list.dart';
import '../widgets/orders_empty_view.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: l10n.ordersTabLabel),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            child: AmansiTabBar(
              labels: [l10n.ordersTabAll, l10n.ordersTabToReview, l10n.ordersTabRefunds],
              selectedIndex: _tab,
              onChanged: (index) => setState(() => _tab = index),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              0 => const OrderHistoryList(),
              1 => Center(child: OrdersEmptyView(title: l10n.ordersToReviewEmpty)),
              _ => Center(child: OrdersEmptyView(title: l10n.ordersRefundsEmpty)),
            },
          ),
        ],
      ),
    );
  }
}
