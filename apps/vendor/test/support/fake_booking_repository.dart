import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:vendor_app/core/state/api_page.dart';
import 'package:vendor_app/features/bookings/data/booking_repository.dart';
import 'package:vendor_app/features/bookings/data/booking_view.dart';

import 'test_orders.dart';

class FakeBookingRepository implements BookingRepository {
  List<BookingDto> bookings = [];
  ApiException? listFailure;
  ApiException? actionFailure;
  final List<String> actions = [];
  int lists = 0;

  BookingView _viewOf(BookingDto booking) => switch (booking.status) {
    BookingStatus.pending when booking.isOpenAt(noon) => BookingView.requests,
    BookingStatus.accepted when booking.isOpenAt(noon) => BookingView.upcoming,
    _ => BookingView.history,
  };

  List<BookingDto> _in(BookingView view) => bookings.where((booking) => _viewOf(booking) == view).toList();

  @override
  Future<ApiPage<BookingDto>> list(BookingView view, {required int page, required int size}) async {
    lists++;
    if (listFailure case final failure?) throw failure;
    final found = _in(view);
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<int> waitingCount() async {
    if (listFailure case final failure?) throw failure;
    return _in(BookingView.requests).length;
  }

  void _answer(String action, String id, BookingStatus status, [String? reason]) {
    if (actionFailure case final failure?) throw failure;
    actions.add([action, id, ?reason].join(' '));
    bookings = [
      for (final booking in bookings)
        booking.id == id
            ? BookingDto(
                id: booking.id,
                locationId: booking.locationId,
                locationName: booking.locationName,
                businessDisplayName: booking.businessDisplayName,
                startsAt: booking.startsAt,
                partySize: booking.partySize,
                occasion: booking.occasion,
                contactPhone: booking.contactPhone,
                status: status,
                reason: reason,
                items: booking.items,
                estimatedTotal: booking.estimatedTotal,
                createdAt: booking.createdAt,
              )
            : booking,
    ];
  }

  @override
  Future<void> accept(String bookingId) async => _answer('accept', bookingId, BookingStatus.accepted);

  @override
  Future<void> decline(String bookingId, String reason) async =>
      _answer('decline', bookingId, BookingStatus.declined, reason);

  @override
  Future<void> cancel(String bookingId, String reason) async =>
      _answer('cancel', bookingId, BookingStatus.cancelled, reason);
}
