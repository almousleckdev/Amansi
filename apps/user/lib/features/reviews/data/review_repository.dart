import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:amansi_network/amansi_network.dart';

import 'review_filter.dart';
import 'location_reviews_dto.dart';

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

  Future<void> report(String reviewId, ReviewReportReason reason) async {
    await _client.post('/api/v1/customer/reviews/$reviewId/report', data: {'reason': reason.apiValue});
  }
}
