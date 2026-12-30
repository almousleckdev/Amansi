import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/vendor_order.dart';
import '../order_error_message.dart';
import '../order_refusal.dart';
import '../preparation_time.dart';
import '../providers/order_board_provider.dart';
import '../providers/order_provider.dart';
import '../show_refusal_sheet.dart';
import '../widgets/accept_order_header.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/action_button.dart';
import '../widgets/order_dishes.dart';
import '../widgets/preparation_time_picker.dart';

class AcceptOrderScreen extends ConsumerStatefulWidget {
  const AcceptOrderScreen({super.key, required this.order});

  final VendorOrder order;

  @override
  ConsumerState<AcceptOrderScreen> createState() => _AcceptOrderScreenState();
}

class _AcceptOrderScreenState extends ConsumerState<AcceptOrderScreen> {
  int _minutes = PreparationTime.usual;
  bool _answering = false;

  Future<void> _accept() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _answering = true);
    try {
      await ref.read(orderBoardProvider.notifier).apply((orders) => orders.accept(widget.order.id, _minutes));
      if (mounted) _leave(l10n.orderAcceptedMessage, AmansiMessageTone.success);
    } on ApiException catch (failure) {
      if (!mounted) return;
      final message = orderErrorMessage(context, failure);
      if (failure.kind == ApiErrorKind.conflict) return _leave(message, AmansiMessageTone.error);
      showAmansiMessage(context, message, tone: AmansiMessageTone.error);
      setState(() => _answering = false);
    }
  }

  Future<void> _refuse() async {
    setState(() => _answering = true);
    final refused = await showRefusalSheet(context, ref, widget.order, OrderRefusal.reject);
    if (!mounted) return;
    if (refused) return Navigator.of(context).pop();
    setState(() => _answering = false);
    _leaveIfAnswered(ref.read(orderProvider(widget.order.id)).valueOrNull);
  }

  void _leaveIfAnswered(VendorOrder? order) {
    if (_answering || order == null || order.status == OrderStatus.placed) return;
    _answering = true;
    _leave(AppLocalizations.of(context).orderNoLongerWaiting, AmansiMessageTone.warning);
  }

  void _leave(String message, AmansiMessageTone tone) {
    showAmansiMessage(context, message, tone: tone);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = orderProvider(widget.order.id);
    ref.listen(provider, (_, order) => _leaveIfAnswered(order.valueOrNull));
    final order = ref.watch(provider).valueOrNull ?? widget.order;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AmansiColors.primary,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AcceptOrderHeader(order: order),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AmansiSpacing.m),
                  children: [
                    AmansiSectionCard(
                      title: order.shortCode,
                      subtitle: order.reference,
                      trailing: AmansiStatusPill(label: l10n.paidFact, tone: AmansiStatusTone.positive),
                      child: OrderDishes(order: order),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomActionBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PreparationTimePicker(
                minutes: _minutes,
                onChanged: _answering ? null : (minutes) => setState(() => _minutes = minutes),
              ),
              const SizedBox(height: AmansiSpacing.m),
              Row(
                children: [
                  Expanded(
                    child: ActionButton.secondary(label: l10n.refuseAction, onPressed: _answering ? null : _refuse),
                  ),
                  const SizedBox(width: AmansiSpacing.s),
                  Expanded(
                    flex: 2,
                    child: ActionButton(label: l10n.acceptInAction(_minutes), loading: _answering, onPressed: _accept),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
