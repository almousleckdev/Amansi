import '../data/geo_position_dto.dart';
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

  GeoPositionDto? get riderPosition => delivery?.driverPosition;

  bool get showsDeliveryCode => stage.isRiderAssigned && delivery?.deliveryCode != null;
}
