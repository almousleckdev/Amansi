import '../../../core/network/api_client.dart';
import 'order_dto.dart';

class OrderPage {
  const OrderPage({required this.items, required this.page, required this.size, required this.total});

  final List<OrderDto> items;
  final int page;
  final int size;
  final int total;

  bool get hasMore => (page + 1) * size < total;
}

class OrderRepository {
  OrderRepository(this._client);

  final ApiClient _client;
  static const _basePath = '/api/v1/customer/orders';

  Future<OrderPage> list({int page = 0, int size = 20}) async {
    final response = await _client.get(_basePath, queryParameters: {'page': page, 'size': size});
    final json = response.data as Map<String, dynamic>;
    return OrderPage(
      items: (json['items'] as List).map((item) => OrderDto.fromJson(item as Map<String, dynamic>)).toList(),
      page: json['page'] as int,
      size: json['size'] as int,
      total: (json['total'] as num).toInt(),
    );
  }

  Future<OrderDto> get(String orderId) async {
    final response = await _client.get('$_basePath/$orderId');
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<OrderDto> cancel(String orderId) async {
    final response = await _client.post('$_basePath/$orderId/cancel');
    return OrderDto.fromJson(response.data as Map<String, dynamic>);
  }
}
