import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../application/table_share.dart';
import 'join_request.dart';
import 'table_order_request.dart';
import 'table_seat.dart';
import 'table_visit.dart';

class TableVisitRepository {
  const TableVisitRepository(this._client);

  static const _visits = '/api/v1/customer/table-visits';
  static const _tables = '/api/v1/customer/tables';
  static const _requests = '/api/v1/customer/table-join-requests';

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

  Future<TableVisit> startPayment(String visitId, TableShare share) async => _visit(
    (await _client.post(
      '$_visits/$visitId/payment',
      data: {'expectedTotal': share.amount.toJson(), 'wholeTable': share.wholeTable},
    )).data,
  );

  Future<TableVisit> cancelPayment(String visitId) async =>
      _visit((await _client.post('$_visits/$visitId/payment/cancel')).data);

  Future<TableVisit> askToPayInCash(String visitId, {required bool wholeTable}) async =>
      _visit((await _client.post('$_visits/$visitId/cash-request', data: {'wholeTable': wholeTable})).data);

  Future<TableSeat> seat(String tableCode) async =>
      TableSeat.fromJson((await _client.get('$_tables/$tableCode/seat')).data as Map<String, dynamic>);

  Future<JoinRequest> askToJoin(String tableCode) async =>
      _joinRequest((await _client.post('$_tables/$tableCode/join-requests')).data);

  Future<JoinRequest> joinRequest(String requestId) async =>
      _joinRequest((await _client.get('$_requests/$requestId')).data);

  Future<void> withdrawJoinRequest(String requestId) => _client.post('$_requests/$requestId/cancel');

  Future<void> answerJoinRequest(String visitId, String requestId, {required bool accept}) =>
      _client.post('$_visits/$visitId/join-requests/$requestId/${accept ? 'accept' : 'refuse'}');

  Future<void> leave(String visitId) => _client.post('$_visits/$visitId/leave');

  Future<void> callWaiter(String visitId, TableCallReason reason) =>
      _client.post('$_visits/$visitId/calls', data: {'reason': reason.apiValue});

  JoinRequest _joinRequest(Object? json) => JoinRequest.fromJson(json as Map<String, dynamic>);

  TableVisit _visit(Object? json) => TableVisit.fromJson(json as Map<String, dynamic>);
}
