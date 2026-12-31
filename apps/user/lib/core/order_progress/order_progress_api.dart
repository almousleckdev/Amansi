import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_order_progress/amansi_order_progress.dart';

class OrderProgressApi {
  OrderProgressApi(this._client);

  static const _orders = '/api/v1/customer/order-progress';
  static const _bookings = '/api/v1/customer/booking-progress';

  final ApiClient _client;

  Future<OrderProgressCard> card(ProgressTarget target, {required String language}) async {
    final response = await _client.get(_pathOf(target), queryParameters: {'language': language});
    return OrderProgressCard.fromJson(target.subject, response.data as Map<String, dynamic>);
  }

  Future<List<String>> currentBookings() async {
    final response = await _client.get(_bookings);
    return (response.data as List).cast<String>();
  }

  Future<void> register(OrderProgressToken token, {required String environment}) async {
    final target = token.target;
    await _client.put(
      '${target == null ? _orders : _pathOf(target)}/iphone',
      data: {'token': token.value, 'environment': environment},
    );
  }

  static String _pathOf(ProgressTarget target) => switch (target.subject) {
    ProgressSubject.order => '$_orders/${target.id}',
    ProgressSubject.booking => '$_bookings/${target.id}',
  };
}
