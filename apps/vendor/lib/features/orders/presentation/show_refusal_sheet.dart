import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/vendor_order.dart';
import 'order_error_message.dart';
import 'order_refusal.dart';
import 'providers/order_board_provider.dart';

Future<bool> showRefusalSheet(BuildContext context, WidgetRef ref, VendorOrder order, OrderRefusal refusal) async {
  final l10n = AppLocalizations.of(context);
  final board = ref.read(orderBoardProvider.notifier);
  final refused = await showAmansiModalSheet<bool>(
    context: context,
    backgroundColor: AmansiColors.surface,
    builder: (sheetContext) => AmansiReasonSheet(
      title: refusal.title(l10n, order.shortCode),
      message: l10n.refundNotice,
      reasons: [l10n.soldOutReason, l10n.tooBusyReason, l10n.closingReason],
      otherReason: l10n.otherReason,
      hintText: l10n.messageToCustomer,
      maxLength: OrderRefusal.maxReasonLength,
      submitLabel: refusal.submitLabel(l10n),
      dismissLabel: l10n.keepOrderAction,
      onDismiss: () => Navigator.of(sheetContext).pop(false),
      onSubmit: (reason) async {
        try {
          await board.apply((orders) => refusal.send(orders, order.id, reason));
          if (sheetContext.mounted) Navigator.of(sheetContext).pop(true);
          return null;
        } on ApiException catch (failure) {
          return sheetContext.mounted ? orderErrorMessage(sheetContext, failure) : null;
        }
      },
    ),
  );
  if (refused != true) return false;
  if (context.mounted) showAmansiMessage(context, refusal.doneMessage(l10n), tone: AmansiMessageTone.success);
  return true;
}
