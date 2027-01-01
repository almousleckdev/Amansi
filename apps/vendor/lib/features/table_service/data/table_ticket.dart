import 'package:amansi_table_orders/amansi_table_orders.dart';

import '../../orders/data/board_order.dart';
import '../../orders/data/order_customer.dart';
import '../../orders/data/order_stage.dart';
import 'table_visit.dart';

class TableTicket implements BoardOrder {
  const TableTicket({
    required this.visitId,
    required this.tableNumber,
    required this.locationName,
    required this.order,
    this.customer,
  });

  factory TableTicket.fromJson(Map<String, dynamic> json) => TableTicket(
    visitId: json['visitId'] as String,
    tableNumber: (json['tableNumber'] as num).toInt(),
    locationName: json['locationName'] as String,
    customer: OrderCustomer.maybeFromJson(json['customer']),
    order: TableOrder.fromJson(json['order'] as Map<String, dynamic>),
  );

  final String visitId;
  final int tableNumber;
  @override
  final String locationName;
  final OrderCustomer? customer;
  final TableOrder order;

  @override
  String get id => order.id;

  @override
  OrderStage? get stage => switch (order.status) {
    TableOrderStatus.placed => OrderStage.waiting,
    TableOrderStatus.accepted || TableOrderStatus.preparing => OrderStage.kitchen,
    _ => null,
  };

  @override
  DateTime get receivedAt => order.receivedAt;

  @override
  DateTime get neededAt => order.receivedAt;

  @override
  DateTime? get respondBy => order.answerDeadline;

  TableTicket answeredIn(TableVisit visit) => TableTicket(
    visitId: visitId,
    tableNumber: tableNumber,
    locationName: locationName,
    customer: customer,
    order: visit.orders.where((answered) => answered.id == id).firstOrNull ?? order,
  );
}
