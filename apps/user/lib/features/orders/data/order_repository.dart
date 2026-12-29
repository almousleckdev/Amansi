import 'package:amansi_network/amansi_network.dart';

import 'delivery_details_change.dart';
import 'order_dto.dart';
import 'order_page.dart';

class OrderRepository {
  OrderRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/orders';

  Future<OrderPage> list({int page = 0, int size = 20, bool includeRemoved = false}) async {
    final response = await _client.get(
      _basePath,
      queryParameters: {'page': page, 'size': size, if (includeRemoved) 'includeRemoved': true},
    );
    final json = response.data as Map<String, dynamic>;
    return OrderPage(
      items: (json['items'] as List).map((item) => OrderDto.fromJson(item as Map<String, dynamic>)).toList(),
      page: json['page'] as int,
      size: json['size'] as int,
      total: (json['total'] as num).toInt(),
    );
  }

  Future<void> removeFromHistory(String orderId) async {
    await _client.delete('$_basePath/$orderId');
  }

  Future<OrderDto> get(String orderId) async {
    final response = await _client.get('$_basePath/$orderId');
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderDto> requestExpedite(String orderId) async {
    final response = await _client.post('$_basePath/$orderId/expedite');
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderDto> changeDeliveryDetails(String orderId, DeliveryDetailsChange change) async {
    final response = await _client.patch('$_basePath/$orderId/delivery-details', data: change.toJson());
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderDto> cancel(String orderId, String reason) async {
    final response = await _client.post('$_basePath/$orderId/cancel', data: {'reason': reason});
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }
}
