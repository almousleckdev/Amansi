import 'order_rider.dart';

abstract interface class OrderRiderRepository {
  Future<OrderRider?> find(String orderId);
}
