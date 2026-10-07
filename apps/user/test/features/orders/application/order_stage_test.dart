import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/application/order_stage.dart';
import 'package:user_app/features/orders/data/delivery_status.dart';
import 'package:user_app/features/orders/data/order_status.dart';

import '../support/order_fixtures.dart';

void main() {
  OrderStage stage(OrderStatus status, [DeliveryStatus? delivery]) =>
      OrderStage.of(buildTrackedOrder(status: status), delivery == null ? null : buildTracking(status: delivery));

  test('an order before the kitchen is waiting for the restaurant, then being prepared', () {
    expect(stage(OrderStatus.pendingPayment), OrderStage.pendingPayment);
    expect(stage(OrderStatus.placed), OrderStage.awaitingRestaurant);
    expect(stage(OrderStatus.accepted), OrderStage.preparing);
    expect(stage(OrderStatus.preparing), OrderStage.preparing);
  });

  test('a ready order without an assigned rider is looking for one', () {
    expect(stage(OrderStatus.readyForPickup), OrderStage.findingRider);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.unassigned), OrderStage.findingRider);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.dispatchFailed), OrderStage.findingRider);
  });

  test('the rider steps map to the matching stage', () {
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.assigned), OrderStage.riderToRestaurant);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.enRouteToVendor), OrderStage.riderToRestaurant);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.arrivedAtVendor), OrderStage.riderAtRestaurant);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.pickedUp), OrderStage.riderOnTheWay);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.enRouteToCustomer), OrderStage.riderOnTheWay);
    expect(stage(OrderStatus.readyForPickup, DeliveryStatus.arrivedAtCustomer), OrderStage.riderArrived);
  });

  test('delivered, rejected and cancelled orders are closed', () {
    expect(stage(OrderStatus.delivered).isClosed, isTrue);
    expect(stage(OrderStatus.rejected).isClosed, isTrue);
    expect(stage(OrderStatus.cancelled).isClosed, isTrue);
    expect(stage(OrderStatus.preparing).isClosed, isFalse);
  });
}
