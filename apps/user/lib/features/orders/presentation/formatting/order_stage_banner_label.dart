import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_stage.dart';

String orderStageBannerLabel(AppLocalizations l10n, OrderStage stage) => switch (stage) {
  OrderStage.pendingPayment => l10n.bannerStagePendingPayment,
  OrderStage.awaitingRestaurant => l10n.bannerStageAwaitingRestaurant,
  OrderStage.preparing => l10n.bannerStagePreparing,
  OrderStage.findingRider => l10n.bannerStageFindingRider,
  OrderStage.riderToRestaurant => l10n.bannerStageRiderEnRoute,
  OrderStage.riderAtRestaurant => l10n.bannerStageRiderAtRestaurant,
  OrderStage.riderOnTheWay => l10n.bannerStageDelivering,
  OrderStage.riderArrived => l10n.bannerStageRiderArrived,
  OrderStage.delivered => l10n.bannerStageDelivered,
  OrderStage.rejected => l10n.bannerStageRejected,
  OrderStage.cancelled => l10n.bannerStageCancelled,
};
