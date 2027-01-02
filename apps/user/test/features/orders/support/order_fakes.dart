import 'package:amansi_live_tracking/amansi_live_tracking.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';
import 'package:user_app/features/orders/data/delivery_tracking_repository.dart';
import 'package:user_app/features/orders/data/order_review_dto.dart';
import 'package:user_app/features/orders/data/order_review_repository.dart';
import 'package:user_app/features/orders/data/order_review_submission.dart';
import 'package:user_app/features/orders/data/tracking_dto.dart';
import 'package:user_app/features/orders/data/visit_to_review.dart';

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

  final List<VisitToReview> visits = [];

  @override
  Future<List<VisitToReview>> visitsToReview() async => [...visits];

  @override
  Future<OrderReviewDto> writeForVisit(String visitId, OrderReviewSubmission submission) async {
    if (writeError != null) throw writeError!;
    submitted.add(submission);
    visits.removeWhere((visit) => visit.id == visitId);
    return OrderReviewDto(id: 'review-2', rating: submission.rating, kind: ReviewKind.onSite, marks: submission.marks);
  }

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
