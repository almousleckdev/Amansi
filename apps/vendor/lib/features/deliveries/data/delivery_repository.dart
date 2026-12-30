import '../../../core/state/api_page.dart';
import 'order_delivery.dart';

abstract interface class DeliveryRepository {
  Future<ApiPage<OrderDelivery>> list({required int page, required int size});
}
