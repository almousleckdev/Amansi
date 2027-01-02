import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import '../../money/data/report_period.dart';
import 'attendance_action.dart';
import 'booking_agenda.dart';
import 'booking_figures.dart';
import 'booking_repository.dart';
import 'booking_view.dart';
import 'guest_booking.dart';
import 'table_choice.dart';
import 'vendor_booking.dart';

class ApiBookingRepository implements BookingRepository {
  const ApiBookingRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/bookings';

  final ApiClient _client;

  @override
  Future<ApiPage<VendorBooking>> list(BookingView view, {required int page, required int size}) async {
    final response = await _client.get(_root, queryParameters: {'view': view.apiName, 'page': page, 'size': size});
    return ApiPage.fromJson(response.data as Map<String, dynamic>, VendorBooking.fromJson);
  }

  @override
  Future<BookingFigures> figures(ReportPeriod period) async {
    final response = await _client.get(
      '${ApiActor.vendor.apiRoot}/analytics/bookings',
      queryParameters: period.toQuery(),
    );
    return BookingFigures.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<BookingAgenda> agenda(String locationId, DateTime day) async {
    final response = await _client.get(
      '$_root/agenda',
      queryParameters: {'locationId': locationId, 'date': formatOperatingDate(day)},
    );
    return BookingAgenda.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VendorBooking> find(String bookingId) async {
    final response = await _client.get('$_root/$bookingId');
    return VendorBooking.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<int> waitingCount() async {
    final response = await _client.get('$_root/counts');
    return ((response.data as Map<String, dynamic>)[BookingView.requests.apiName] as num).toInt();
  }

  @override
  Future<void> accept(String bookingId, {List<String>? tableIds}) =>
      _client.post('$_root/$bookingId/accept', data: tableIds == null ? null : {'tableIds': tableIds});

  @override
  Future<void> decline(String bookingId, String reason) =>
      _client.post('$_root/$bookingId/decline', data: {'reason': reason});

  @override
  Future<void> cancel(String bookingId, String reason) =>
      _client.post('$_root/$bookingId/cancel', data: {'reason': reason});

  @override
  Future<List<TableChoice>> tableChoices(String bookingId) async {
    final response = await _client.get('$_root/$bookingId/tables');
    return TableChoice.listFromJson(response.data);
  }

  @override
  Future<List<SlotDto>> freeTimes(String locationId, DateTime day, int guests) async {
    final response = await _client.get(
      '$_root/free-times',
      queryParameters: {'locationId': locationId, 'date': formatOperatingDate(day), 'partySize': guests},
    );
    return _times(response.data);
  }

  @override
  Future<List<SlotDto>> timesForClients(String locationId, DateTime day, int guests) async {
    final response = await _client.get(
      '${ApiActor.customer.apiRoot}/storefront/locations/$locationId/booking-slots',
      queryParameters: {'date': formatOperatingDate(day), 'partySize': guests},
    );
    return _times(response.data);
  }

  static List<SlotDto> _times(Object? data) => [
    for (final slot in data as List<dynamic>) SlotDto.fromJson(slot as Map<String, dynamic>),
  ];

  @override
  Future<List<TableChoice>> freeTables(String locationId, DateTime startsAt, int guests) async {
    final response = await _client.get(
      '$_root/free-tables',
      queryParameters: {
        'locationId': locationId,
        'date': formatOperatingDate(operatingTime(startsAt)),
        'time': formatOperatingTime(startsAt),
        'partySize': guests,
      },
    );
    return TableChoice.listFromJson(response.data);
  }

  @override
  Future<void> add(GuestBooking booking) => _client.post(_root, data: booking.toJson());

  @override
  Future<VendorBooking> moveTo(String bookingId, List<String> tableIds, {String? message}) async {
    final response = await _client.put('$_root/$bookingId/tables', data: {'tableIds': tableIds, 'message': ?message});
    return VendorBooking.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<VendorBooking> record(String bookingId, AttendanceAction action) async {
    final booking = '$_root/$bookingId';
    final response = await switch (action) {
      AttendanceAction.arrived => _client.post('$booking/arrived'),
      AttendanceAction.noShow => _client.post('$booking/no-show'),
      AttendanceAction.left => _client.post('$booking/left'),
      AttendanceAction.clear => _client.delete('$booking/attendance'),
    };
    return VendorBooking.fromJson(response.data as Map<String, dynamic>);
  }
}
