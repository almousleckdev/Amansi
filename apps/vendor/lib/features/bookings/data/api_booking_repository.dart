import 'package:amansi_bookings/amansi_bookings.dart';
import 'package:amansi_network/amansi_network.dart';

import '../../../core/state/api_page.dart';
import 'booking_repository.dart';
import 'booking_view.dart';

class ApiBookingRepository implements BookingRepository {
  const ApiBookingRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/bookings';

  final ApiClient _client;

  @override
  Future<ApiPage<BookingDto>> list(BookingView view, {required int page, required int size}) async {
    final response = await _client.get(_root, queryParameters: {'view': view.apiName, 'page': page, 'size': size});
    return ApiPage.fromJson(response.data as Map<String, dynamic>, BookingDto.fromJson);
  }

  @override
  Future<int> waitingCount() async {
    final response = await _client.get('$_root/counts');
    return ((response.data as Map<String, dynamic>)[BookingView.requests.apiName] as num).toInt();
  }

  @override
  Future<void> accept(String bookingId) => _client.post('$_root/$bookingId/accept');

  @override
  Future<void> decline(String bookingId, String reason) =>
      _client.post('$_root/$bookingId/decline', data: {'reason': reason});

  @override
  Future<void> cancel(String bookingId, String reason) =>
      _client.post('$_root/$bookingId/cancel', data: {'reason': reason});
}
