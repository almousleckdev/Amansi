import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';

import '../../../core/state/api_page.dart';
import 'review_filter.dart';
import 'review_repository.dart';
import 'vendor_review.dart';

class ApiReviewRepository implements ReviewRepository {
  const ApiReviewRepository(this._client);

  static final _root = '${ApiActor.vendor.apiRoot}/reviews';

  final ApiClient _client;

  Future<Map<String, dynamic>> _read(Map<String, dynamic> query) async =>
      (await _client.get(_root, queryParameters: query)).data as Map<String, dynamic>;

  @override
  Future<ApiPage<VendorReview>> list(ReviewFilter filter, {required int page, required int size}) async {
    final answer = await _read({'answered': ?filter.isAnswered, 'page': page, 'size': size});
    return ApiPage.fromJson(answer['reviews'] as Map<String, dynamic>, VendorReview.fromJson);
  }

  @override
  Future<RatingSummaryDto> summary() async {
    final answer = await _read({'size': 1});
    return RatingSummaryDto.fromJson(answer['summary'] as Map<String, dynamic>);
  }

  @override
  Future<ReviewReplyDto> reply(String reviewId, String body) async {
    final response = await _client.put('$_root/$reviewId/reply', data: {'body': body});
    return ReviewReplyDto.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> report(String reviewId, ReviewReportReason reason) =>
      _client.post('$_root/$reviewId/report', data: {'reason': reason.apiValue});
}
