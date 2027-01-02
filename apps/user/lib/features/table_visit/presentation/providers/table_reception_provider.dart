import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/network_providers.dart';
import '../../../booking/data/arrival_outcome.dart';
import '../../../booking/data/booking_arrival.dart';
import '../../../restaurant/application/past_dish.dart';
import '../../../restaurant/application/past_dishes.dart';
import '../../../user_auth/presentation/providers/session_provider.dart';
import '../../application/table_reception.dart';
import '../../data/seat_state.dart';
import '../../data/table_seat.dart';

final tableReceptionProvider = FutureProvider.autoDispose.family<TableReception, String>((ref, code) async {
  final signedIn = ref.watch(isSignedInProvider);
  final storefront = ref.watch(storefrontRepositoryProvider);
  final visits = ref.watch(tableVisitRepositoryProvider);
  final bookings = ref.watch(bookingRepositoryProvider);
  final table = await storefront.fetchTable(code);
  final seat = signedIn ? await visits.seat(code) : TableSeat.free;
  final arrival = signedIn && seat.state != SeatState.yours ? await bookings.arrive(code) : BookingArrival.notExpected;
  final chosen = arrival.booking?.items ?? const <BookingItemDto>[];
  final startsWithThem = arrival.outcome == ArrivalOutcome.arrived && seat.state == SeatState.free;
  final canOrder = table.takesOrders && table.location.canOrder;
  return TableReception(
    table: table,
    seat: seat,
    arrival: arrival,
    dishes: chosen.isNotEmpty && startsWithThem && canOrder
        ? PastDishes.onTodaysMenu(PastDish.ofBooking(chosen), await storefront.fetchMenu(table.location.id))
        : PastDishes.none,
  );
});
