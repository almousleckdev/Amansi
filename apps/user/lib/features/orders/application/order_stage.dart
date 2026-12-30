import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../data/order_dto.dart';
import '../data/order_status.dart';
import '../data/tracking_dto.dart';

enum OrderStage {
  pendingPayment,
  awaitingRestaurant,
  preparing,
  findingRider,
  riderToRestaurant,
  riderAtRestaurant,
  riderOnTheWay,
  riderArrived,
  delivered,
  rejected,
  cancelled;

  static OrderStage of(OrderDto order, TrackingDto? tracking) => switch (order.status) {
    OrderStatus.pendingPayment => pendingPayment,
    OrderStatus.placed => awaitingRestaurant,
    OrderStatus.accepted || OrderStatus.preparing => preparing,
    OrderStatus.rejected => rejected,
    OrderStatus.cancelled => cancelled,
    OrderStatus.delivered => delivered,
    OrderStatus.readyForPickup => _ofDelivery(tracking?.status),
  };

  static OrderStage _ofDelivery(DeliveryStatus? status) => switch (status) {
    null || DeliveryStatus.unassigned || DeliveryStatus.dispatchFailed => findingRider,
    DeliveryStatus.assigned || DeliveryStatus.enRouteToVendor => riderToRestaurant,
    DeliveryStatus.arrivedAtVendor => riderAtRestaurant,
    DeliveryStatus.pickedUp || DeliveryStatus.enRouteToCustomer => riderOnTheWay,
    DeliveryStatus.arrivedAtCustomer => riderArrived,
    DeliveryStatus.delivered => delivered,
    DeliveryStatus.cancelled => cancelled,
  };

  bool get isRiderAssigned =>
      this == riderToRestaurant || this == riderAtRestaurant || this == riderOnTheWay || this == riderArrived;

  bool get isClosed => this == delivered || this == rejected || this == cancelled;
}
