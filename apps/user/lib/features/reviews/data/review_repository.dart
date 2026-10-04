import '../../../core/network/api_client.dart';
import 'review_dtos.dart';

class ReviewRepository {
  ReviewRepository(this._client);

  final ApiClient _client;
  static const _pageSize = 20;

  Future<LocationReviewsDto> fetch(String locationId, ReviewFilter filter) async {
    final response = await _client.get(
      '/api/v1/customer/storefront/locations/$locationId/reviews',
      queryParameters: {'filter': filter.apiValue, 'page': 0, 'size': _pageSize},
    );
    return LocationReviewsDto.fromJson(response.data as Map<String, dynamic>);
  }
}
