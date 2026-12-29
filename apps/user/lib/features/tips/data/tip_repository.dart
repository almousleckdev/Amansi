import 'package:amansi_network/amansi_network.dart';

import 'order_tip_status_dto.dart';
import 'started_tip_dto.dart';
import 'tip_dto.dart';
import 'tip_page_dto.dart';

class TipRepository {
  TipRepository(this._client);

  static const pageSize = 20;

  final ApiClient _client;

  String _orderPath(String orderId) => '/api/v1/customer/orders/$orderId/tip';

  Future<OrderTipStatusDto> statusOf(String orderId) async {
    final response = await _client.get(_orderPath(orderId));
    return OrderTipStatusDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<StartedTipDto> start(String orderId, int amountMinorUnits) async {
    final response = await _client.post(_orderPath(orderId), data: {'amountMinorUnits': amountMinorUnits});
    return StartedTipDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TipDto> confirm(String orderId) async {
    final response = await _client.post('${_orderPath(orderId)}/confirm');
    return TipDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<TipPageDto> history({required int page}) async {
    final response = await _client.get('/api/v1/customer/tips', queryParameters: {'page': page, 'size': pageSize});
    return TipPageDto.fromJson(response.data as Map<String, dynamic>);
  }
}
