import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:user_app/features/table_visit/data/open_table_payment.dart';
import 'package:user_app/features/table_visit/data/table_visit.dart';
import 'package:user_app/features/table_visit/data/visited_restaurant.dart';

import '../../restaurant/support/fakes.dart';

TableVisit testVisit({
  List<TableOrder> orders = const [],
  int people = 2,
  int due = 0,
  int paid = 0,
  bool open = true,
  bool canPay = false,
  bool cashAsked = false,
  OpenTablePayment? payment,
  List<TablePerson> company = const [],
  List<WaitingPerson> waiting = const [],
  TableCall? call,
}) => TableVisit(
  id: 'visit-1',
  tableNumber: 5,
  partySize: people,
  openedAt: DateTime.utc(2027, 1, 1, 20),
  closedAt: open ? null : DateTime.utc(2027, 1, 1, 21),
  restaurant: const VisitedRestaurant(
    locationId: 'loc-1',
    businessName: 'Chez Fatou',
    locationName: 'Badalabougou',
    city: 'Bamako',
    phoneNumber: '+22370000001',
  ),
  orders: orders,
  dueInCash: xof(due),
  paid: xof(paid),
  canPay: canPay,
  cashAskedAt: cashAsked ? DateTime.utc(2027, 1, 1, 21) : null,
  openPayment: payment,
  people: company,
  waiting: waiting,
  call: call,
);
