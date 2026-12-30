import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/core/state/api_page.dart';
import 'package:vendor_app/features/deliveries/data/delivery_repository.dart';
import 'package:vendor_app/features/deliveries/data/order_delivery.dart';

class FakeDeliveryRepository implements DeliveryRepository {
  List<OrderDelivery> deliveries = [];
  ApiException? failure;
  int reads = 0;

  @override
  Future<ApiPage<OrderDelivery>> list({required int page, required int size}) async {
    reads++;
    if (failure case final failure?) throw failure;
    return ApiPage(
      items: deliveries.skip(page * size).take(size).toList(),
      page: page,
      size: size,
      total: deliveries.length,
    );
  }
}
