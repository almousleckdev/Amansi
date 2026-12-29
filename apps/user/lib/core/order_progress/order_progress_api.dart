import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';

class OrderProgressApi {
  OrderProgressApi(this._client);

  static const _path = '/api/v1/customer/order-progress';

  final ApiClient _client;

  Future<OrderProgressCard> card(String orderId, {required String language}) async {
    final response = await _client.get('$_path/$orderId', queryParameters: {'language': language});
    return OrderProgressCard.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> register(OrderProgressToken token, {required String environment}) async {
    final orderId = token.orderId;
    await _client.put(
      orderId == null ? '$_path/iphone' : '$_path/$orderId/iphone',
      data: {'token': token.value, 'environment': environment},
    );
  }
}
