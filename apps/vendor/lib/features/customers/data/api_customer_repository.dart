import 'package:amansi_network/amansi_network.dart';

import 'customer_details.dart';
import 'customer_repository.dart';
import 'restaurant_customer.dart';

class ApiCustomerRepository implements CustomerRepository {
  const ApiCustomerRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/customers';

  final ApiClient _client;

  @override
  Future<ApiPage<RestaurantCustomer>> list({required bool regularsOnly, required int page, required int size}) async {
    final response = await _client.get(
      _root,
      queryParameters: {'regularsOnly': regularsOnly, 'page': page, 'size': size},
    );
    return ApiPage.fromJson(response.data as Map<String, dynamic>, RestaurantCustomer.fromJson);
  }

  @override
  Future<CustomerDetails> details(String customerId) async =>
      CustomerDetails.fromJson((await _client.get('$_root/$customerId')).data as Map<String, dynamic>);
}
