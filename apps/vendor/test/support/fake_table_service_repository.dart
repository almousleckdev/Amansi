import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';
import 'package:vendor_app/features/table_service/data/cash_collection.dart';
import 'package:vendor_app/features/table_service/data/table_service_repository.dart';
import 'package:vendor_app/features/table_service/data/table_ticket.dart';
import 'package:vendor_app/features/table_service/data/table_visit.dart';
import 'package:vendor_app/features/table_service/data/visit_outcome.dart';

import 'test_orders.dart';
import 'test_visits.dart';

class FakeTableServiceRepository implements TableServiceRepository {
  List<TableVisit> visits = [];
  ApiException? failure;
  bool enabled = true;
  bool staffCollects = false;
  final List<String> actions = [];

  void _act(String action) {
    if (failure case final failure?) throw failure;
    actions.add(action);
  }

  TableVisit _visitOf(String orderId) => visits.firstWhere((visit) => visit.orders.any((order) => order.id == orderId));

  Future<TableVisit> _answer(String action, String orderId, TableOrderStatus next, {String? reason}) async {
    _act([action, orderId, ?reason].join(' '));
    final visit = _visitOf(orderId);
    final answered = testVisit(
      visit.tableNumber,
      orders: [
        for (final order in visit.orders)
          if (order.id == orderId)
            testTableOrder(
              order.id,
              status: next,
              payment: order.payment,
              paid: order.isPaid,
              total: order.total.amountMinorUnits,
              placedAt: order.placedAt,
              reason: reason,
            )
          else
            order,
      ],
    );
    _replace(answered);
    return answered;
  }

  void _replace(TableVisit changed) => visits = [for (final visit in visits) visit.id == changed.id ? changed : visit];

  @override
  Future<List<TableTicket>> ordersInProgress() async => [
    for (final visit in visits.where((visit) => visit.isOpen))
      for (final order in visit.orders.where((order) => order.isInProgress))
        TableTicket(
          visitId: visit.id,
          tableNumber: visit.tableNumber,
          locationName: 'Badalabougou',
          customer: visit.customer,
          order: order,
        ),
  ];

  @override
  Future<TableVisit> accept(String orderId) => _answer('accept', orderId, TableOrderStatus.accepted);

  @override
  Future<TableVisit> reject(String orderId, String reason) =>
      _answer('reject', orderId, TableOrderStatus.rejected, reason: reason);

  @override
  Future<TableVisit> startPreparing(String orderId) => _answer('prepare', orderId, TableOrderStatus.preparing);

  @override
  Future<TableVisit> serve(String orderId) => _answer('serve', orderId, TableOrderStatus.served);

  @override
  Future<TableVisit> cancel(String orderId, String reason) =>
      _answer('cancel', orderId, TableOrderStatus.cancelled, reason: reason);

  @override
  Future<List<TableVisit>> openVisits(String locationId) async => visits.where((visit) => visit.isOpen).toList();

  @override
  Future<TableVisit> visit(String visitId) async => visits.firstWhere((visit) => visit.id == visitId);

  @override
  Future<ApiPage<TableVisit>> closedVisits({VisitOutcome? outcome, required int page, required int size}) async {
    final closed = visits.where((visit) => !visit.isOpen && (outcome == null || visit.outcome == outcome)).toList();
    return ApiPage(items: closed, page: page, size: size, total: closed.length);
  }

  @override
  Future<void> collect(
    String visitId, {
    required MoneyDto due,
    required MoneyDto given,
    required String requestId,
    String? personId,
  }) async {
    _act(['collect $visitId ${due.amountMinorUnits} ${given.amountMinorUnits}', ?personId].join(' '));
    final known = await visit(visitId);
    _replace(
      testVisit(
        known.tableNumber,
        orders: known.orders,
        paid: known.paid.amountMinorUnits + due.amountMinorUnits,
        due: 0,
        cash: [CashCollection(id: 'cash1', amount: due, collectedAt: noon)],
      ),
    );
  }

  @override
  Future<void> correct(String visitId, String collectionId, String reason) async =>
      _act('correct $visitId $collectionId $reason');

  @override
  Future<void> free(String visitId) async {
    _act('free $visitId');
    visits = visits.where((visit) => visit.id != visitId).toList();
  }

  @override
  Future<void> closeUnpaid(String visitId, String reason) async {
    _act('unpaid $visitId $reason');
    visits = visits.where((visit) => visit.id != visitId).toList();
  }

  @override
  Future<bool> takesOrders(String locationId) async => enabled;

  @override
  Future<bool> setTakesOrders(String locationId, {required bool enabled}) async {
    _act('ordering $enabled');
    return this.enabled = enabled;
  }

  @override
  Future<bool> staffMayCollect() async => staffCollects;

  @override
  Future<bool> setStaffMayCollect({required bool allowed}) async {
    _act('staff $allowed');
    return staffCollects = allowed;
  }

  @override
  Future<void> answerJoinRequest(String visitId, String requestId, {required bool accept}) async =>
      _act('${accept ? 'let in' : 'turn away'} $requestId');

  @override
  Future<void> removePerson(String visitId, String personId) async => _act('remove $personId');

  @override
  Future<void> giveGift(String visitId, String giftId) async => _act('give $giftId');

  @override
  Future<void> answerCall(String visitId, String callId) async => _act('answer $callId');
}
