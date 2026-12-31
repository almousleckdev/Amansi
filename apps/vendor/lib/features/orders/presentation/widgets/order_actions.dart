import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../data/order_repository.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../order_error_message.dart';
import '../order_refusal.dart';
import '../providers/order_board_provider.dart';
import '../screens/accept_order_screen.dart';
import '../show_refusal_sheet.dart';
import '../../../../core/widgets/action_button.dart';

class OrderActions extends ConsumerStatefulWidget {
  const OrderActions({super.key, required this.order, this.canCancel = false});

  final VendorOrder order;
  final bool canCancel;

  @override
  ConsumerState<OrderActions> createState() => _OrderActionsState();
}

class _OrderActionsState extends ConsumerState<OrderActions> {
  bool _busy = false;

  Future<void> _advance(Future<VendorOrder> Function(OrderRepository orders) action, String doneMessage) async {
    setState(() => _busy = true);
    try {
      await ref.read(orderBoardProvider.notifier).apply(action);
      if (mounted) showAmansiMessage(context, doneMessage, tone: AmansiMessageTone.success);
    } on ApiException catch (failure) {
      if (mounted) showAmansiMessage(context, orderErrorMessage(context, failure), tone: AmansiMessageTone.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _accept() =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AcceptOrderScreen(order: widget.order)));

  void _refuse(OrderRefusal refusal) => showRefusalSheet(context, ref, widget.order, refusal);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allowed = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.orderUpdate) ?? false),
    );
    if (!allowed) return const SizedBox.shrink();
    final id = widget.order.id;
    return switch (widget.order.status) {
      OrderStatus.placed => Row(
        children: [
          Expanded(
            child: ActionButton.secondary(label: l10n.refuseAction, onPressed: () => _refuse(OrderRefusal.reject)),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Expanded(
            flex: 2,
            child: ActionButton(label: l10n.acceptAction, onPressed: _accept),
          ),
        ],
      ),
      OrderStatus.accepted => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ActionButton(
            label: l10n.startAction,
            loading: _busy,
            onPressed: () => _advance((orders) => orders.startPreparing(id), l10n.orderStartedMessage),
          ),
          if (widget.canCancel) ...[
            const SizedBox(height: AmansiSpacing.s),
            ActionButton.secondary(
              label: l10n.cancelOrderAction,
              onPressed: _busy ? null : () => _refuse(OrderRefusal.cancel),
            ),
          ],
        ],
      ),
      OrderStatus.preparing => SizedBox(
        width: double.infinity,
        child: ActionButton(
          label: l10n.markReadyAction,
          loading: _busy,
          onPressed: () => _advance((orders) => orders.markReady(id), l10n.orderReadyMessage),
        ),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
