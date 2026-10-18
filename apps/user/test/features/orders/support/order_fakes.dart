import 'package:flutter/widgets.dart';
import 'package:user_app/core/network/api_exception.dart';
import 'package:user_app/features/orders/data/delivery_tracking_repository.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/orders/data/order_review_repository.dart';
import 'package:user_app/features/orders/data/order_review_submission.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';
import 'package:user_app/features/orders/presentation/map/tracking_map_data.dart';

class FakeDeliveryTrackingRepository implements DeliveryTrackingRepository {
  final Map<String, TrackingDto?> trackings = {};
  Duration latency = Duration.zero;
  int fetches = 0;

  @override
  Future<TrackingDto?> fetch(String orderId) async {
    fetches++;
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return trackings[orderId];
  }
}

class RecordingTrackingMap {
  TrackingMapData? last;

  Widget build(TrackingMapData data) {
    last = data;
    return const SizedBox.expand(key: Key('tracking_map'));
  }
}

class FakeOrderReviewRepository implements OrderReviewRepository {
  final Map<String, OrderReviewDto> reviews = {};
  final List<OrderReviewSubmission> submitted = [];
  ApiException? writeError;

  @override
  Future<OrderReviewDto?> find(String orderId) async => reviews[orderId];

  @override
  Future<List<OrderReviewDto>> mine() async => reviews.values.toList();

  @override
  Future<OrderReviewDto> write(String orderId, OrderReviewSubmission submission) async {
    if (writeError != null) throw writeError!;
    submitted.add(submission);
    final review = OrderReviewDto(
      id: 'review-1',
      orderId: orderId,
      rating: submission.rating,
      comment: submission.comment,
      driverRating: submission.driverRating,
    );
    reviews[orderId] = review;
    return review;
  }
}
