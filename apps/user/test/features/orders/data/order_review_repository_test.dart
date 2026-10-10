import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_app/features/orders/data/order_review_repository.dart';
import 'package:user_app/features/orders/data/order_review_submission.dart';

import '../../../support/recording_http_adapter.dart';

Map<String, dynamic> _reviewJson({List<String> imageUrls = const []}) => {
  'id': 'review-1',
  'orderId': 'order-1',
  'rating': 5,
  'comment': 'Délicieux',
  'imageUrls': imageUrls,
  'createdAt': '2026-10-07T12:00:00Z',
};

void main() {
  late RecordingHttpAdapter adapter;
  late OrderReviewRepository repository;
  late Directory folder;

  setUp(() {
    adapter = RecordingHttpAdapter();
    repository = OrderReviewRepository(adapter.client);
    folder = Directory.systemTemp.createTempSync('review-photos');
  });

  tearDown(() => folder.deleteSync(recursive: true));

  String photo(String name) {
    final file = File('${folder.path}/$name.jpg')..writeAsBytesSync(List.filled(32, 7));
    return file.path;
  }

  test('a review without photos is sent as it is, with no upload', () async {
    adapter.nextResponse = _reviewJson();

    await repository.write('order-1', const OrderReviewSubmission(rating: 5, comment: 'Délicieux'));

    expect(adapter.requests.map((request) => request.path), ['/api/v1/customer/orders/order-1/review']);
    expect((adapter.requests.single.body! as Map)['imageUrls'], isEmpty);
  });

  test('uploads each photo first, then sends the review with the stored addresses in order', () async {
    adapter.responsesByPath['/api/v1/customer/review-images'] = {'url': 'https://cdn.test/photo.jpg'};
    adapter.responsesByPath['/api/v1/customer/orders/order-1/review'] = _reviewJson(
      imageUrls: ['https://cdn.test/photo.jpg', 'https://cdn.test/photo.jpg'],
    );

    final review = await repository.write(
      'order-1',
      OrderReviewSubmission(rating: 5, photoPaths: [photo('a'), photo('b')]),
    );

    expect(adapter.requests.map((request) => request.path), [
      '/api/v1/customer/review-images',
      '/api/v1/customer/review-images',
      '/api/v1/customer/orders/order-1/review',
    ]);
    final upload = adapter.requests.first.body! as FormData;
    expect(upload.files.single.key, 'file');
    expect((adapter.requests.last.body! as Map)['imageUrls'], [
      'https://cdn.test/photo.jpg',
      'https://cdn.test/photo.jpg',
    ]);
    expect(review.imageUrls, hasLength(2));
  });
}
