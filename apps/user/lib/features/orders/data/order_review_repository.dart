import 'package:amansi_network/amansi_network.dart';
import 'package:dio/dio.dart';

import 'order_review_dto.dart';
import 'order_review_submission.dart';
import 'visit_to_review.dart';

class OrderReviewRepository {
  OrderReviewRepository(this._client);

  static const _visits = '/api/v1/customer/visits-to-review';

  final ApiClient _client;

  Future<OrderReviewDto?> find(String orderId) async {
    try {
      final response = await _client.get('/api/v1/customer/orders/$orderId/review');
      return OrderReviewDto.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (error) {
      if (error.kind == ApiErrorKind.accountNotFound) return null;
      rethrow;
    }
  }

  Future<List<OrderReviewDto>> mine() async {
    final response = await _client.get('/api/v1/customer/reviews');
    return [for (final item in response.data as List<dynamic>) OrderReviewDto.fromJson(item as Map<String, dynamic>)];
  }

  Future<List<VisitToReview>> visitsToReview() async {
    final response = await _client.get(_visits);
    return [for (final item in response.data as List<dynamic>) VisitToReview.fromJson(item as Map<String, dynamic>)];
  }

  Future<OrderReviewDto> write(String orderId, OrderReviewSubmission submission) =>
      _send('/api/v1/customer/orders/$orderId/review', submission);

  Future<OrderReviewDto> writeForVisit(String visitId, OrderReviewSubmission submission) =>
      _send('$_visits/$visitId/review', submission);

  Future<OrderReviewDto> _send(String path, OrderReviewSubmission submission) async {
    final imageUrls = [for (final photo in submission.photoPaths) await _uploadPhoto(photo)];
    final response = await _client.post(path, data: submission.toJson(imageUrls: imageUrls));
    return OrderReviewDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> _uploadPhoto(String path) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(path)});
    final response = await _client.post('/api/v1/customer/review-images', data: form);
    return (response.data as Map<String, dynamic>)['url'] as String;
  }
}
