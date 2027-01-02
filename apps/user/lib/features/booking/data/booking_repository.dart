import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'booking_arrival.dart';
import 'booking_details.dart';
import 'new_booking_request.dart';

class BookingRepository {
  BookingRepository(this._client);

  final ApiClient _client;

  Future<List<SlotDto>> fetchSlots(String locationId, DateTime day, int partySize, {String? excludingBookingId}) async {
    final response = await _client.get(
      '/api/v1/customer/storefront/locations/$locationId/booking-slots',
      queryParameters: {
        'date': formatOperatingDate(day),
        'partySize': partySize,
        'excludingBookingId': ?excludingBookingId,
      },
    );
    return (response.data as List).map((slot) => SlotDto.fromJson(slot as Map<String, dynamic>)).toList();
  }

  Future<BookingDto> create(NewBookingRequest request) async {
    final response = await _client.post('/api/v1/customer/bookings', data: request.toJson());
    return BookingDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ApiPage<BookingDto>> page({String? locationId, int page = 0, int size = PagedListController.pageSize}) async {
    final response = await _client.get(
      '/api/v1/customer/bookings',
      queryParameters: {'locationId': ?locationId, 'page': page, 'size': size},
    );
    return ApiPage.fromJson(response.data as Map<String, dynamic>, BookingDto.fromJson);
  }

  Future<BookingDto> find(String bookingId) async {
    final response = await _client.get('/api/v1/customer/bookings/$bookingId');
    return BookingDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<BookingArrival> arrive(String tableCode) async {
    final response = await _client.post('/api/v1/customer/booking-arrivals', data: {'tableCode': tableCode});
    return BookingArrival.fromJson(response.data as Map<String, dynamic>);
  }

  Future<BookingDto> confirm(String bookingId) async {
    final response = await _client.post('/api/v1/customer/bookings/$bookingId/confirm');
    return BookingDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<BookingDto> revise(String bookingId, BookingDetails details) async {
    final response = await _client.put('/api/v1/customer/bookings/$bookingId', data: details.toJson());
    return BookingDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> delete(String bookingId) async {
    await _client.delete('/api/v1/customer/bookings/$bookingId');
  }

  Future<BookingDto> cancel(String bookingId, String reason) async {
    final response = await _client.post('/api/v1/customer/bookings/$bookingId/cancel', data: {'reason': reason});
    return BookingDto.fromJson(response.data as Map<String, dynamic>);
  }
}
