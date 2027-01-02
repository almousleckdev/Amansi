import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'table_order_request.dart';
import 'table_visit.dart';

class TableVisitRepository {
  const TableVisitRepository(this._client);

  static const _visits = '/api/v1/customer/table-visits';

  final ApiClient _client;

  Future<TableVisit> start({
    required String tableCode,
    required int partySize,
    required TableOrderRequest order,
  }) async => _visit(
    (await _client.post(_visits, data: {'tableCode': tableCode, 'partySize': partySize, 'order': order.toJson()})).data,
  );

  Future<TableVisit> addOrder(String visitId, TableOrderRequest order) async =>
      _visit((await _client.post('$_visits/$visitId/orders', data: order.toJson())).data);

  Future<TableVisit> find(String visitId) async => _visit((await _client.get('$_visits/$visitId')).data);

  Future<List<TableVisit>> open() async => [
    for (final visit in (await _client.get('$_visits/open')).data as List<dynamic>)
      TableVisit.fromJson(visit as Map<String, dynamic>),
  ];

  Future<ApiPage<TableVisit>> list({required int page, required int size}) async => ApiPage.fromJson(
    (await _client.get(_visits, queryParameters: {'page': page, 'size': size})).data as Map<String, dynamic>,
    TableVisit.fromJson,
  );

  Future<TableVisit> cancelOrder(String orderId) async =>
      _visit((await _client.post('/api/v1/customer/table-orders/$orderId/cancel')).data);

  Future<TableVisit> startPayment(String visitId, MoneyDto expectedTotal) async =>
      _visit((await _client.post('$_visits/$visitId/payment', data: {'expectedTotal': expectedTotal.toJson()})).data);

  Future<TableVisit> cancelPayment(String visitId) async =>
      _visit((await _client.post('$_visits/$visitId/payment/cancel')).data);

  Future<TableVisit> askToPayInCash(String visitId) async =>
      _visit((await _client.post('$_visits/$visitId/cash-request')).data);

  TableVisit _visit(Object? json) => TableVisit.fromJson(json as Map<String, dynamic>);
}
