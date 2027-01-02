import 'package:amansi_bookings/amansi_bookings.dart';

import '../../booking/data/arrival_outcome.dart';
import '../../booking/data/booking_arrival.dart';
import '../../restaurant/application/past_dishes.dart';
import '../data/table_dto.dart';
import '../data/table_seat.dart';

class TableReception {
  const TableReception({required this.table, required this.seat, required this.arrival, required this.dishes});

  final TableDto table;
  final TableSeat seat;
  final BookingArrival arrival;
  final PastDishes dishes;

  bool get hasArrived => arrival.outcome == ArrivalOutcome.arrived;

  List<int> get bookedTables => arrival.outcome == ArrivalOutcome.otherTable
      ? [for (final table in arrival.booking?.tables ?? const <BookingTable>[]) table.number]
      : const [];
}
