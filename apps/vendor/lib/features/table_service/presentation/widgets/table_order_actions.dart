import 'dart:async';

import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_action_runner.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../account/data/vendor_permission.dart';
import '../../../account/presentation/vendor_account_provider.dart';
import '../../../orders/presentation/providers/order_board_provider.dart';
import '../../../orders/presentation/widgets/answer_buttons.dart';
import '../../../orders/presentation/widgets/step_buttons.dart';
import '../../data/table_service_repository.dart';
import '../../data/table_visit.dart';
import '../show_table_refusal_sheet.dart';
import '../table_error_message.dart';
import '../table_order_refusal.dart';

class TableOrderActions extends ConsumerStatefulWidget {
  const TableOrderActions({super.key, required this.tableNumber, required this.order, this.canCancel = false});

  final int tableNumber;
  final TableOrder order;
  final bool canCancel;

  @override
  ConsumerState<TableOrderActions> createState() => _TableOrderActionsState();
}

class _TableOrderActionsState extends ConsumerState<TableOrderActions> with ApiActionRunner {
  Future<void> _advance(Future<TableVisit> Function(TableServiceRepository tables) action, String doneMessage) async {
    final done = await run(
      () => ref.read(orderBoardProvider.notifier).applyAtTable(action),
      describe: tableErrorMessage,
    );
    if (done && mounted) showAmansiMessage(context, doneMessage, tone: AmansiMessageTone.success);
  }

  void _refuse(TableOrderRefusal refusal) => unawaited(
    showTableRefusalSheet(context, ref, tableNumber: widget.tableNumber, order: widget.order, refusal: refusal),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final allowed = ref.watch(
      vendorAccountProvider.select((account) => account.valueOrNull?.can(VendorPermission.orderUpdate) ?? false),
    );
    if (!allowed) return const SizedBox.shrink();
    final id = widget.order.id;
    return switch (widget.order.status) {
      TableOrderStatus.placed => AnswerButtons(
        accepting: busy,
        onRefuse: () => _refuse(TableOrderRefusal.reject),
        onAccept: () => _advance((tables) => tables.accept(id), l10n.orderAcceptedMessage),
      ),
      TableOrderStatus.accepted => StepButtons(
        label: l10n.startAction,
        busy: busy,
        onPressed: () => _advance((tables) => tables.startPreparing(id), l10n.orderStartedMessage),
        onCancel: widget.canCancel ? () => _refuse(TableOrderRefusal.cancel) : null,
      ),
      TableOrderStatus.preparing => StepButtons(
        label: l10n.servedAction,
        busy: busy,
        onPressed: () => _advance((tables) => tables.serve(id), l10n.orderServedMessage),
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
