import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:user_app/features/table_visit/data/table_order_request.dart';
import 'package:user_app/features/table_visit/data/table_visit.dart';
import 'package:user_app/features/table_visit/data/table_visit_repository.dart';

import 'test_order_at_table.dart';
import 'test_visit.dart';

class FakeTableVisitRepository implements TableVisitRepository {
  final List<TableVisit> visits = [];
  final List<TableOrderRequest> sent = [];
  final List<String> cancelled = [];
  ApiException? failure;
  String? tableCode;
  int? partySize;

  TableOrder _orderOf(TableOrderRequest request) => testOrderAtTable(
    'order${sent.length}',
    status: request.payment == TablePayment.app ? TableOrderStatus.pendingPayment : TableOrderStatus.placed,
    payment: request.payment,
    total: request.total.amountMinorUnits,
  );

  TableVisit _keep(TableVisit visit) {
    visits
      ..removeWhere((known) => known.id == visit.id)
      ..add(visit);
    return visit;
  }

  void _send(TableOrderRequest order) {
    sent.add(order);
    if (failure case final failure?) throw failure;
  }

  @override
  Future<TableVisit> start({
    required String tableCode,
    required int partySize,
    required TableOrderRequest order,
  }) async {
    _send(order);
    this.tableCode = tableCode;
    this.partySize = partySize;
    return _keep(testVisit(orders: [_orderOf(order)], people: partySize));
  }

  @override
  Future<TableVisit> addOrder(String visitId, TableOrderRequest order) async {
    _send(order);
    return _keep(testVisit(orders: [...(await find(visitId)).orders, _orderOf(order)]));
  }

  @override
  Future<TableVisit> find(String visitId) async => visits.firstWhere((visit) => visit.id == visitId);

  @override
  Future<List<TableVisit>> open() async => visits.where((visit) => visit.isOpen).toList();

  @override
  Future<ApiPage<TableVisit>> list({required int page, required int size}) async =>
      ApiPage(items: [...visits], page: page, size: size, total: visits.length);

  @override
  Future<TableVisit> cancelOrder(String orderId) async {
    if (failure case final failure?) throw failure;
    cancelled.add(orderId);
    return _keep(testVisit());
  }
}
