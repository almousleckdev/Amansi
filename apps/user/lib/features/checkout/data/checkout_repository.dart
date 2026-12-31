import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_network/amansi_network.dart';

import '../../orders/data/order_dto.dart';
import 'checkout_quote_dto.dart';
import 'checkout_request_dto.dart';

class CheckoutRepository {
  CheckoutRepository(this._client);

  final ApiClient _client;

  Future<CheckoutQuoteDto> quote(CheckoutRequestDto request) async {
    final response = await _client.post('/api/v1/customer/checkout/quote', data: request.toJson());
    return CheckoutQuoteDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderDto> placeOrder(CheckoutRequestDto request, MoneyDto expectedTotal, {required String requestId}) async {
    final response = await _client.post(
      '/api/v1/customer/orders',
      data: {
        ...request.toJson(expectedTotal: expectedTotal),
        'requestId': requestId,
      },
    );
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }
}
