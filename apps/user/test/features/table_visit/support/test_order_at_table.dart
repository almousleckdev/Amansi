import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:amansi_table_orders/testing.dart';

TableOrder testOrderAtTable(
  String id, {
  TableOrderStatus status = TableOrderStatus.placed,
  TablePayment payment = TablePayment.cash,
  bool paid = false,
  int total = 5500,
}) => testTableOrder(
  id,
  status: status,
  payment: payment,
  paid: paid,
  total: total,
  placedAt: DateTime.utc(2027, 1, 1, 20),
);
