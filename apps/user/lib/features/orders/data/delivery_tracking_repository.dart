import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_kind.dart';
import '../../../core/network/api_exception.dart';
import 'tracking_dto.dart';

class DeliveryTrackingRepository {
  DeliveryTrackingRepository(this._client);

  final ApiClient _client;

  Future<TrackingDto?> fetch(String orderId) async {
    try {
      final response = await _client.get('/api/v1/customer/orders/$orderId/delivery');
      return TrackingDto.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.accountNotFound) return null;
      rethrow;
    }
  }
}
