import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/refresh_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/presentation/providers/current_delivery_controller.dart';
import '../../../dispatch/data/history_outcome.dart';
import '../widgets/active_orders_tab.dart';
import '../providers/history_list_controller.dart';
import '../widgets/history_tab.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  static const _sheetRadius = 24.0;

  int _tab = 0;

  void _refresh() {
    ref.invalidate(currentDeliveryProvider);
    for (final outcome in HistoryOutcome.values) {
      ref.invalidate(historyListProvider(outcome));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.primary,
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AmansiSpacing.l),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.ordersTitle,
                        style: const TextStyle(color: AmansiColors.surface, fontSize: 20, fontWeight: FontWeight.w600),
                      ),
                    ),
                    RefreshButton(onPrimary: true, onPressed: _refresh),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(_sheetRadius)),
                child: ColoredBox(
                  color: AmansiColors.surface,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AmansiSpacing.m),
                        child: AmansiTabBar(
                          labels: [l10n.tabActive, l10n.tabCompleted, l10n.tabCancelled],
                          selectedIndex: _tab,
                          onChanged: (index) => setState(() => _tab = index),
                        ),
                      ),
                      Expanded(
                        child: switch (_tab) {
                          0 => const ActiveOrdersTab(),
                          1 => const HistoryTab(outcome: HistoryOutcome.delivered),
                          _ => const HistoryTab(outcome: HistoryOutcome.released),
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
