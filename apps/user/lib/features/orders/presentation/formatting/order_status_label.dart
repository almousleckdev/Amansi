import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';

String orderStatusLabel(AppLocalizations l10n, OrderStatus status) => switch (status) {
  OrderStatus.pendingPayment => l10n.stagePendingPayment,
  OrderStatus.placed => l10n.stageAwaitingRestaurant,
  OrderStatus.accepted || OrderStatus.preparing => l10n.stagePreparing,
  OrderStatus.readyForPickup => l10n.statusInDelivery,
  OrderStatus.delivered => l10n.stageDelivered,
  OrderStatus.rejected => l10n.stageRejected,
  OrderStatus.cancelled => l10n.stageCancelled,
};
