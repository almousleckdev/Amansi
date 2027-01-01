import '../../../table_service/data/table_ticket.dart';
import '../../../table_service/data/table_visit.dart';
import '../../data/board_order.dart';
import '../../data/order_stage.dart';
import '../../data/vendor_order.dart';

class OrderBoard {
  const OrderBoard({required this.orders, this.upToDate = true});

  final List<BoardOrder> orders;
  final bool upToDate;

  List<BoardOrder> get waiting => at(OrderStage.waiting);

  List<BoardOrder> get kitchen => at(OrderStage.kitchen);

  List<BoardOrder> get ready => at(OrderStage.ready);

  bool get hasSeveralLocations => {for (final order in orders) order.locationName}.length > 1;

  List<BoardOrder> at(OrderStage stage) =>
      orders.where((order) => order.stage == stage).toList()..sort((a, b) => a.neededAt.compareTo(b.neededAt));

  VendorOrder? find(String orderId) =>
      orders.whereType<VendorOrder>().where((order) => order.id == orderId).firstOrNull;

  TableTicket? ticketOf(String orderId) =>
      orders.whereType<TableTicket>().where((ticket) => ticket.id == orderId).firstOrNull;

  OrderBoard outdated() => OrderBoard(orders: orders, upToDate: false);

  OrderBoard withAnswered(VendorOrder answered) => _having([
    for (final order in orders)
      if (order.id != answered.id) order,
    answered,
  ]);

  OrderBoard withVisit(TableVisit visit) =>
      _having([for (final order in orders) order is TableTicket ? order.answeredIn(visit) : order]);

  OrderBoard _having(List<BoardOrder> latest) => OrderBoard(
    orders: [
      for (final order in latest)
        if (order.stage != null) order,
    ],
    upToDate: upToDate,
  );
}
