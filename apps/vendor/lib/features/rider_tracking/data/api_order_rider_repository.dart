import 'package:amansi_network/amansi_network.dart';

import 'order_rider.dart';
import 'order_rider_repository.dart';

class ApiOrderRiderRepository implements OrderRiderRepository {
  const ApiOrderRiderRepository(this._client);

  final ApiClient _client;

  @override
  Future<OrderRider?> find(String orderId) async {
    try {
      final response = await _client.get('${ApiActor.vendor.apiRoot}/delivery-tracking/orders/$orderId');
      return OrderRider.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (failure) {
      if (failure.kind == ApiErrorKind.accountNotFound) return null;
      rethrow;
    }
  }
}
