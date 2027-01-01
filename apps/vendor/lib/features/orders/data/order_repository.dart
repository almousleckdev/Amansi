import 'package:amansi_network/amansi_network.dart';
import 'order_status.dart';
import 'vendor_order.dart';

abstract interface class OrderRepository {
  Future<ApiPage<VendorOrder>> list({
    required Set<OrderStatus> statuses,
    required bool newestFirst,
    required int page,
    required int size,
  });

  Future<VendorOrder> fetch(String orderId);

  Future<VendorOrder> accept(String orderId, int preparationMinutes);

  Future<VendorOrder> reject(String orderId, String reason);

  Future<VendorOrder> startPreparing(String orderId);

  Future<VendorOrder> markReady(String orderId);

  Future<VendorOrder> cancel(String orderId, String reason);
}
