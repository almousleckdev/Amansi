import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_error_kind.dart';
import '../../../core/network/api_exception.dart';
import 'order_review_dto.dart';
import 'order_review_submission.dart';

class OrderReviewRepository {
  OrderReviewRepository(this._client);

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
    return [
      for (final item in response.data as List<dynamic>) OrderReviewDto.fromJson(item as Map<String, dynamic>),
    ];
  }

  Future<OrderReviewDto> write(String orderId, OrderReviewSubmission submission) async {
    final imageUrls = [for (final path in submission.photoPaths) await _uploadPhoto(path)];
    final response = await _client.post(
      '/api/v1/customer/orders/$orderId/review',
      data: submission.toJson(imageUrls: imageUrls),
    );
    return OrderReviewDto.fromJson(response.data as Map<String, dynamic>);
  }

  Future<String> _uploadPhoto(String path) async {
    final form = FormData.fromMap({'file': await MultipartFile.fromFile(path)});
    final response = await _client.post('/api/v1/customer/review-images', data: form);
    return (response.data as Map<String, dynamic>)['url'] as String;
  }
}
