import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/open_table_visits_provider.dart';
import '../providers/table_visit_provider.dart';
import '../table_error_message.dart';
import '../table_payment_screen.dart';
import 'table_order_steps.dart';

class MyTableOrderCard extends ConsumerStatefulWidget {
  const MyTableOrderCard({super.key, required this.visitId, required this.order, this.orderedBy});

  final String visitId;
  final TableOrder order;
  final String? orderedBy;

  @override
  ConsumerState<MyTableOrderCard> createState() => _MyTableOrderCardState();
}

class _MyTableOrderCardState extends ConsumerState<MyTableOrderCard> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context);
    final order = widget.order;
    final sure = await showAmansiConfirmationDialog(
      context: context,
      title: l10n.tableCancelOrderTitle,
      content: order.isPaid ? l10n.tableCancelPaidMessage : l10n.tableCancelOrderMessage,
      confirmText: l10n.tableCancelOrderAction,
      cancelText: l10n.tableKeepOrderAction,
      isDestructive: true,
    );
    if (!sure || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await ref.read(tableVisitRepositoryProvider).cancelOrder(order.id);
      if (mounted) showAmansiMessage(context, l10n.tableOrderCancelled, tone: AmansiMessageTone.success);
    } on ApiException catch (failure) {
      if (mounted) showAmansiMessage(context, tableErrorMessage(context, failure), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) {
        setState(() => _cancelling = false);
        ref.invalidate(tableVisitProvider(widget.visitId));
        ref.invalidate(openTableVisitsProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = widget.order;
    final waitsForPayment = order.status == TableOrderStatus.pendingPayment;
    final canCancel = waitsForPayment || order.status == TableOrderStatus.placed;
    return TableOrderCard(
      order: order,
      orderedBy: widget.orderedBy,
      actions: !canCancel && !order.isInProgress
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (order.isInProgress) TableOrderSteps(order: order),
                if (order.isInProgress) const SizedBox(height: AmansiSpacing.s),
                if (waitsForPayment)
                  AmansiButton(
                    label: l10n.tablePayNowAction,
                    onPressed: _cancelling
                        ? null
                        : () => Navigator.of(
                            context,
                          ).push(MaterialPageRoute<void>(builder: (_) => tablePaymentScreen(widget.visitId, order))),
                  ),
                if (canCancel)
                  AmansiTextButton(
                    label: l10n.tableCancelOrderAction,
                    color: AmansiColors.danger,
                    onPressed: _cancelling ? null : _cancel,
                  ),
              ],
            ),
    );
  }
}
