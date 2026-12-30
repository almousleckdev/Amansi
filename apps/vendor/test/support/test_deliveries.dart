import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:vendor_app/features/deliveries/data/order_delivery.dart';

import 'test_orders.dart';

OrderDelivery testDelivery(
  String code, {
  DeliveryStatus status = DeliveryStatus.delivered,
  String? riderFirstName = 'Moussa',
  String? neighborhood = 'Hippodrome',
}) => OrderDelivery(
  id: 'delivery-$code',
  orderId: 'id-$code',
  orderReference: 'AMS-7K2Q$code',
  status: status,
  riderFirstName: riderFirstName,
  landmark: 'Près de la mosquée',
  neighborhood: neighborhood,
  distanceMeters: 2440,
  createdAt: noon,
);
