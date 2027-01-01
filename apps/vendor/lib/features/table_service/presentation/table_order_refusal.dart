import '../../../l10n/generated/app_localizations.dart';
import '../data/table_service_repository.dart';
import '../data/table_visit.dart';

enum TableOrderRefusal {
  reject,
  cancel;

  String submitLabel(AppLocalizations l10n, {required bool refunds}) => switch (this) {
    reject => refunds ? l10n.refuseAndRefundAction : l10n.refuseOrderAction,
    cancel => refunds ? l10n.cancelAndRefundAction : l10n.cancelOrderAction,
  };

  String doneMessage(AppLocalizations l10n, {required bool refunds}) => switch (this) {
    reject => refunds ? l10n.orderRefusedMessage : l10n.tableOrderRefusedMessage,
    cancel => refunds ? l10n.orderCancelledMessage : l10n.tableOrderCancelledMessage,
  };

  Future<TableVisit> send(TableServiceRepository tables, String orderId, String reason) => switch (this) {
    reject => tables.reject(orderId, reason),
    cancel => tables.cancel(orderId, reason),
  };
}
