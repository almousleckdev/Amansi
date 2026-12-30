import '../../../l10n/generated/app_localizations.dart';
import '../data/order_repository.dart';
import '../data/vendor_order.dart';

enum OrderRefusal {
  reject,
  cancel;

  static const maxReasonLength = 200;

  String title(AppLocalizations l10n, String code) => switch (this) {
    reject => l10n.refuseTitle(code),
    cancel => l10n.cancelTitle(code),
  };

  String submitLabel(AppLocalizations l10n) => switch (this) {
    reject => l10n.refuseAndRefundAction,
    cancel => l10n.cancelAndRefundAction,
  };

  String doneMessage(AppLocalizations l10n) => switch (this) {
    reject => l10n.orderRefusedMessage,
    cancel => l10n.orderCancelledMessage,
  };

  Future<VendorOrder> send(OrderRepository orders, String orderId, String reason) => switch (this) {
    reject => orders.reject(orderId, reason),
    cancel => orders.cancel(orderId, reason),
  };
}
