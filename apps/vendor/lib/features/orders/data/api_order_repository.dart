import 'package:amansi_network/amansi_network.dart';

import '../../../core/state/api_page.dart';
import 'order_repository.dart';
import 'order_status.dart';
import 'vendor_order.dart';

class ApiOrderRepository implements OrderRepository {
  const ApiOrderRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/orders';

  final ApiClient _client;

  @override
  Future<ApiPage<VendorOrder>> list({
    required Set<OrderStatus> statuses,
    required bool newestFirst,
    required int page,
    required int size,
  }) async {
    final response = await _client.get(
      _root,
      queryParameters: {
        'status': statuses.map((status) => status.apiName).join(','),
        'sort': newestFirst ? 'newest' : 'oldest',
        'page': page,
        'size': size,
      },
    );
    return ApiPage.fromJson(response.data as Map<String, dynamic>, VendorOrder.fromJson);
  }

  @override
  Future<VendorOrder> fetch(String orderId) async {
    final response = await _client.get('$_root/$orderId');
    return VendorOrder.fromJson(response.data as Map<String, dynamic>);
  }

  Future<VendorOrder> _answer(String orderId, String action, [Map<String, dynamic>? data]) async {
    final response = await _client.post('$_root/$orderId/$action', data: data);
    return VendorOrder.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VendorOrder> accept(String orderId, int preparationMinutes) =>
      _answer(orderId, 'accept', {'preparationMinutes': preparationMinutes});

  @override
  Future<VendorOrder> reject(String orderId, String reason) => _answer(orderId, 'reject', {'reason': reason});

  @override
  Future<VendorOrder> startPreparing(String orderId) => _answer(orderId, 'prepare');

  @override
  Future<VendorOrder> markReady(String orderId) => _answer(orderId, 'ready');

  @override
  Future<VendorOrder> cancel(String orderId, String reason) => _answer(orderId, 'cancel', {'reason': reason});
}
