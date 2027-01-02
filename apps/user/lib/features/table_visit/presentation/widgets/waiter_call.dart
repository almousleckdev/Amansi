import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/table_visit.dart';
import '../table_action.dart';
import 'call_waiter_sheet.dart';

class WaiterCall extends ConsumerStatefulWidget {
  const WaiterCall({super.key, required this.visit});

  final TableVisit visit;

  @override
  ConsumerState<WaiterCall> createState() => _WaiterCallState();
}

class _WaiterCallState extends ConsumerState<WaiterCall> with TableAction {
  Future<void> _call() async {
    final reason = await showAmansiModalSheet<TableCallReason>(
      context: context,
      backgroundColor: AmansiColors.surface,
      builder: (_) => const CallWaiterSheet(),
    );
    if (reason == null || !mounted) return;
    await change(widget.visit.id, (visits) => visits.callWaiter(widget.visit.id, reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final call = widget.visit.call;
    if (call != null && call.blocksAnotherAt(ref.watch(clockProvider)())) {
      final reason = TableOrderStrings.of(context).callReason(call.reason).toLowerCase();
      return Text(
        call.isOpen ? l10n.tableWaiterTold(reason) : l10n.tableWaiterComing(reason),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: AmansiTextButton(label: l10n.tableCallWaiterTitle, onPressed: busy ? null : () => unawaited(_call())),
    );
  }
}
