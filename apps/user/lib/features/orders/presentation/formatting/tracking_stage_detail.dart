import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/order_stage.dart';
import '../../application/order_tracking.dart';

String? trackingStageDetail(AppLocalizations l10n, OrderTracking tracking, String localeName) {
  final leg = tracking.delivery?.remaining;
  if (leg == null) return null;
  final distance = distanceLabel(leg.distanceMeters, localeName);
  final summary = switch (tracking.stage) {
    OrderStage.riderToRestaurant => l10n.trackingDistanceFromRestaurant(distance),
    OrderStage.riderOnTheWay => l10n.trackingDistanceFromYou(distance),
    _ => null,
  };
  return summary == null ? null : '$summary · ${l10n.trackingMinutes(leg.minutes)}';
}
