import 'package:amansi_network/amansi_network.dart';

import 'started_payment_dto.dart';
import 'payment_status_dto.dart';

class PaymentRepository {
  PaymentRepository(this._client);

  final ApiClient _client;

  String _path(String orderId) => '/api/v1/customer/orders/$orderId/payment';

  Future<StartedPaymentDto> start(String orderId) async {
    final response = await _client.post(_path(orderId));
    return StartedPaymentDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PaymentStatusDto> confirm(String orderId) async {
    final response = await _client.post('${_path(orderId)}/confirm');
    return PaymentStatusDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PaymentStatusDto> status(String orderId) async {
    final response = await _client.get(_path(orderId));
    return PaymentStatusDto.fromJson(response.data as Map<String, dynamic>);
  }
}
