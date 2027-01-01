import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/ask_in_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../orders/presentation/order_refusal.dart';
import '../../orders/presentation/providers/order_board_provider.dart';
import 'table_error_message.dart';
import 'table_order_refusal.dart';

Future<bool> showTableRefusalSheet(
  BuildContext context,
  WidgetRef ref, {
  required int tableNumber,
  required TableOrder order,
  required TableOrderRefusal refusal,
}) {
  final l10n = AppLocalizations.of(context);
  final refunds = order.isPaid;
  final board = ref.read(orderBoardProvider.notifier);
  return askInSheet(
    context,
    title: l10n.refuseTableTitle(tableNumber),
    message: refunds ? l10n.refundNotice : null,
    reasons: [l10n.soldOutReason, l10n.tooBusyReason, l10n.closingReason],
    otherReason: l10n.otherReason,
    hintText: l10n.messageToCustomer,
    maxLength: OrderRefusal.maxReasonLength,
    submitLabel: refusal.submitLabel(l10n, refunds: refunds),
    dismissLabel: l10n.keepOrderAction,
    doneMessage: refusal.doneMessage(l10n, refunds: refunds),
    describe: tableErrorMessage,
    send: (reason) => board.applyAtTable((tables) => refusal.send(tables, order.id, reason)),
  );
}
