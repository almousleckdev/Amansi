import 'package:amansi_live_tracking/amansi_live_tracking.dart';

import '../data/arrival_window_dto.dart';
import '../data/order_dto.dart';
import '../data/tracking_dto.dart';
import 'order_stage.dart';

class OrderTracking {
  OrderTracking({required this.order, this.delivery}) : stage = OrderStage.of(order, delivery);

  final OrderDto order;
  final TrackingDto? delivery;
  final OrderStage stage;

  GeoPositionDto? get restaurantPosition {
    final latitude = order.location.latitude;
    final longitude = order.location.longitude;
    return latitude == null || longitude == null ? null : GeoPositionDto(latitude: latitude, longitude: longitude);
  }

  GeoPositionDto get customerPosition =>
      GeoPositionDto(latitude: order.delivery.latitude, longitude: order.delivery.longitude);

  ArrivalWindowDto? get arrival => delivery?.arrival ?? order.estimatedArrival;

  GeoPositionDto? get riderPosition => delivery?.driverPosition;

  bool get hasBeenPickedUp => delivery?.status.hasBeenPickedUp ?? false;

  bool get canCancel => _beforeHandOver(order.status.canBeCancelledAfterPayment);

  bool get canEditAddress => _beforeHandOver(order.status.canChangeDeliveryDetails);

  bool get canExpedite => order.status.isBeingPrepared && order.expediteRequestedAt == null;

  bool _beforeHandOver(bool statusAllows) => statusAllows && !hasBeenPickedUp;

  bool get showsDeliveryCode => stage.isRiderAssigned && delivery?.deliveryCode != null;
}
