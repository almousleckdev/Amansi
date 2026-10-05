import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_stage.dart';

String orderStageLabel(AppLocalizations l10n, OrderStage stage) => switch (stage) {
  OrderStage.pendingPayment => l10n.stagePendingPayment,
  OrderStage.awaitingRestaurant => l10n.stageAwaitingRestaurant,
  OrderStage.preparing => l10n.stagePreparing,
  OrderStage.findingRider => l10n.stageFindingRider,
  OrderStage.riderToRestaurant => l10n.stageRiderToRestaurant,
  OrderStage.riderAtRestaurant => l10n.stageRiderAtRestaurant,
  OrderStage.riderOnTheWay => l10n.stageRiderOnTheWay,
  OrderStage.riderArrived => l10n.stageRiderArrived,
  OrderStage.delivered => l10n.stageDelivered,
  OrderStage.rejected => l10n.stageRejected,
  OrderStage.cancelled => l10n.stageCancelled,
};
