import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'table_service_repository.dart';
import 'table_ticket.dart';
import 'table_visit.dart';
import 'visit_outcome.dart';

class ApiTableServiceRepository implements TableServiceRepository {
  const ApiTableServiceRepository(this._client);

  static final _root = ApiActor.vendor.apiRoot;

  final ApiClient _client;

  Future<Map<String, dynamic>> _get(String path, [Map<String, dynamic>? query]) async =>
      (await _client.get('$_root/$path', queryParameters: query)).data as Map<String, dynamic>;

  Future<List<T>> _list<T>(String path, T Function(Map<String, dynamic> json) read) async => [
    for (final item in (await _client.get('$_root/$path')).data as List<dynamic>) read(item as Map<String, dynamic>),
  ];

  Future<Map<String, dynamic>> _send(String path, [Map<String, dynamic>? data]) async =>
      (await _client.post('$_root/$path', data: data)).data as Map<String, dynamic>;

  Future<TableVisit> _answer(String orderId, String action, [Map<String, dynamic>? data]) async =>
      TableVisit.fromJson(await _send('table-orders/$orderId/$action', data));

  Future<bool> _set(String path, String field, {required bool value}) async =>
      ((await _client.put('$_root/$path', data: {field: value})).data as Map<String, dynamic>)[field] as bool;

  @override
  Future<List<TableTicket>> ordersInProgress() => _list('table-orders', TableTicket.fromJson);

  @override
  Future<TableVisit> accept(String orderId) => _answer(orderId, 'accept');

  @override
  Future<TableVisit> reject(String orderId, String reason) => _answer(orderId, 'reject', {'reason': reason});

  @override
  Future<TableVisit> startPreparing(String orderId) => _answer(orderId, 'prepare');

  @override
  Future<TableVisit> serve(String orderId) => _answer(orderId, 'serve');

  @override
  Future<TableVisit> cancel(String orderId, String reason) => _answer(orderId, 'cancel', {'reason': reason});

  @override
  Future<List<TableVisit>> openVisits(String locationId) =>
      _list('locations/$locationId/table-visits', TableVisit.fromJson);

  @override
  Future<TableVisit> visit(String visitId) async => TableVisit.fromJson(await _get('table-visits/$visitId'));

  @override
  Future<ApiPage<TableVisit>> closedVisits({VisitOutcome? outcome, required int page, required int size}) async =>
      ApiPage.fromJson(
        await _get('table-visits/closed', {'outcome': ?outcome?.apiName, 'page': page, 'size': size}),
        TableVisit.fromJson,
      );

  @override
  Future<void> collect(
    String visitId, {
    required MoneyDto due,
    required MoneyDto given,
    required String requestId,
    String? personId,
  }) => _send('table-visits/$visitId/cash', {
    'amount': due.toJson(),
    'tendered': given.toJson(),
    'requestId': requestId,
    'personId': ?personId,
  });

  @override
  Future<void> answerJoinRequest(String visitId, String requestId, {required bool accept}) =>
      _client.post('$_root/table-visits/$visitId/join-requests/$requestId/${accept ? 'accept' : 'refuse'}');

  @override
  Future<void> removePerson(String visitId, String personId) =>
      _client.post('$_root/table-visits/$visitId/people/$personId/remove');

  @override
  Future<void> answerCall(String visitId, String callId) =>
      _client.post('$_root/table-visits/$visitId/calls/$callId/answer');

  @override
  Future<void> giveGift(String visitId, String giftId) =>
      _client.post('$_root/table-visits/$visitId/gifts/$giftId/give');

  @override
  Future<void> correct(String visitId, String collectionId, String reason) =>
      _send('table-visits/$visitId/cash/$collectionId/reverse', {'reason': reason});

  @override
  Future<void> free(String visitId) => _send('table-visits/$visitId/free');

  @override
  Future<void> closeUnpaid(String visitId, String reason) =>
      _send('table-visits/$visitId/left-unpaid', {'reason': reason});

  @override
  Future<bool> takesOrders(String locationId) async =>
      (await _get('locations/$locationId/table-ordering'))['enabled'] as bool;

  @override
  Future<bool> setTakesOrders(String locationId, {required bool enabled}) =>
      _set('locations/$locationId/table-ordering', 'enabled', value: enabled);

  @override
  Future<bool> staffMayCollect() async => (await _get('cash-policy'))['staffMayCollect'] as bool;

  @override
  Future<bool> setStaffMayCollect({required bool allowed}) => _set('cash-policy', 'staffMayCollect', value: allowed);
}
