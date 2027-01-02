import 'package:amansi_network/amansi_network.dart';

import 'customer_loyalty_dto.dart';

class LoyaltyRepository {
  LoyaltyRepository(this._client);

  final ApiClient _client;

  Future<CustomerLoyaltyDto> mine() async {
    final response = await _client.get('/api/v1/customer/loyalty');
    return CustomerLoyaltyDto.fromJson(response.data as Map<String, dynamic>);
  }
}
