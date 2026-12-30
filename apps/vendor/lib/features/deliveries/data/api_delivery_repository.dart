import 'package:amansi_network/amansi_network.dart';

import '../../../core/state/api_page.dart';
import 'delivery_repository.dart';
import 'order_delivery.dart';

class ApiDeliveryRepository implements DeliveryRepository {
  const ApiDeliveryRepository(this._client);

  final ApiClient _client;

  @override
  Future<ApiPage<OrderDelivery>> list({required int page, required int size}) async {
    final response = await _client.get(
      '${ApiActor.vendor.apiRoot}/deliveries',
      queryParameters: {'page': page, 'size': size},
    );
    return ApiPage.fromJson(response.data as Map<String, dynamic>, OrderDelivery.fromJson);
  }
}
