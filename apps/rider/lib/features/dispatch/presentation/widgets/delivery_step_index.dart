import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

int deliveryStepIndex(DeliveryStatus status) => switch (status) {
  DeliveryStatus.unassigned || DeliveryStatus.assigned || DeliveryStatus.enRouteToVendor => 0,
  DeliveryStatus.arrivedAtVendor => 1,
  DeliveryStatus.pickedUp || DeliveryStatus.enRouteToCustomer || DeliveryStatus.arrivedAtCustomer => 2,
  DeliveryStatus.delivered || DeliveryStatus.dispatchFailed || DeliveryStatus.cancelled => 3,
};
