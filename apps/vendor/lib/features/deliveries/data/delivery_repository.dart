import 'package:amansi_network/amansi_network.dart';
import 'order_delivery.dart';

abstract interface class DeliveryRepository {
  Future<ApiPage<OrderDelivery>> list({required int page, required int size});
}
