import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';

String orderStatusLabel(AppLocalizations l10n, OrderStatus status) => switch (status) {
  OrderStatus.placed => l10n.statusPlaced,
  OrderStatus.accepted => l10n.statusAccepted,
  OrderStatus.preparing => l10n.statusPreparing,
  OrderStatus.readyForPickup => l10n.statusReady,
  OrderStatus.delivered => l10n.statusDelivered,
  OrderStatus.rejected => l10n.statusRejected,
  OrderStatus.cancelled => l10n.statusCancelled,
};
