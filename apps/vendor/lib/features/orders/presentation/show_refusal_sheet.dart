import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/ask_in_sheet.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/vendor_order.dart';
import 'order_error_message.dart';
import 'order_refusal.dart';
import 'providers/order_board_provider.dart';

Future<bool> showRefusalSheet(BuildContext context, WidgetRef ref, VendorOrder order, OrderRefusal refusal) {
  final l10n = AppLocalizations.of(context);
  final board = ref.read(orderBoardProvider.notifier);
  return askInSheet(
    context,
    title: refusal.title(l10n, order.shortCode),
    message: l10n.refundNotice,
    reasons: [l10n.soldOutReason, l10n.tooBusyReason, l10n.closingReason],
    otherReason: l10n.otherReason,
    hintText: l10n.messageToCustomer,
    maxLength: OrderRefusal.maxReasonLength,
    submitLabel: refusal.submitLabel(l10n),
    dismissLabel: l10n.keepOrderAction,
    doneMessage: refusal.doneMessage(l10n),
    describe: orderErrorMessage,
    send: (reason) => board.apply((orders) => refusal.send(orders, order.id, reason)),
  );
}
