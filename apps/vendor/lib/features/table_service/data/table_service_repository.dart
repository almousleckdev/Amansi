import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'table_ticket.dart';
import 'table_visit.dart';
import 'visit_outcome.dart';

abstract interface class TableServiceRepository {
  Future<List<TableTicket>> ordersInProgress();

  Future<TableVisit> accept(String orderId);

  Future<TableVisit> reject(String orderId, String reason);

  Future<TableVisit> startPreparing(String orderId);

  Future<TableVisit> serve(String orderId);

  Future<TableVisit> cancel(String orderId, String reason);

  Future<List<TableVisit>> openVisits(String locationId);

  Future<TableVisit> visit(String visitId);

  Future<ApiPage<TableVisit>> closedVisits({VisitOutcome? outcome, required int page, required int size});

  Future<void> collect(
    String visitId, {
    required MoneyDto due,
    required MoneyDto given,
    required String requestId,
    String? personId,
  });

  Future<void> answerJoinRequest(String visitId, String requestId, {required bool accept});

  Future<void> removePerson(String visitId, String personId);

  Future<void> answerCall(String visitId, String callId);

  Future<void> giveGift(String visitId, String giftId);

  Future<void> correct(String visitId, String collectionId, String reason);

  Future<void> free(String visitId);

  Future<void> closeUnpaid(String visitId, String reason);

  Future<bool> takesOrders(String locationId);

  Future<bool> setTakesOrders(String locationId, {required bool enabled});

  Future<bool> staffMayCollect();

  Future<bool> setStaffMayCollect({required bool allowed});
}
