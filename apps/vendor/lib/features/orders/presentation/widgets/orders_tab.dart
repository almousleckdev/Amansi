import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import '../providers/order_board.dart';

enum OrdersTab {
  waiting,
  kitchen,
  ready;

  List<VendorOrder> ordersOf(OrderBoard board) => switch (this) {
    waiting => board.waiting,
    kitchen => board.kitchen,
    ready => board.ready,
  };

  String emptyTitle(AppLocalizations l10n) => switch (this) {
    waiting => l10n.newOrdersEmptyTitle,
    kitchen => l10n.kitchenEmptyTitle,
    ready => l10n.readyEmptyTitle,
  };

  String emptyMessage(AppLocalizations l10n) => switch (this) {
    waiting => l10n.newOrdersEmptyMessage,
    kitchen => l10n.kitchenEmptyMessage,
    ready => l10n.readyEmptyMessage,
  };
}
