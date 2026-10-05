import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../dispatch/data/history_outcome.dart';
import '../widgets/active_orders_tab.dart';
import '../widgets/history_tab.dart';
import '../../../../core/widgets/pill_tabs.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _sheetRadius = 24.0;

  int _tab = 0;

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
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AmansiSpacing.l,
                    AmansiSpacing.l,
                    AmansiSpacing.l,
                    AmansiSpacing.l,
                  ),
                  child: Text(
                    l10n.ordersTitle,
                    style: const TextStyle(color: AmansiColors.surface, fontSize: 30, fontWeight: FontWeight.w800),
                  ),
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
                        child: PillTabs(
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
