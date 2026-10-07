import 'package:user_app/features/reviews/data/review_filter.dart';
import 'package:user_app/features/reviews/data/rating_summary_dto.dart';
import 'package:user_app/features/reviews/data/review_dto.dart';
import 'package:user_app/features/reviews/data/location_reviews_dto.dart';
import 'package:user_app/features/reviews/data/review_repository.dart';
import 'package:user_app/features/reviews/data/review_report_reason.dart';

ReviewDto buildReview({
  String id = 'r-1',
  String reviewerName = 'Awa T.',
  int rating = 5,
  String? comment = 'Très bon repas.',
  DateTime? createdAt,
}) =>
    ReviewDto(
      id: id,
      reviewerName: reviewerName,
      rating: rating,
      comment: comment,
      createdAt: createdAt ?? DateTime.now().subtract(const Duration(days: 2)),
    );

LocationReviewsDto buildReviews({List<ReviewDto>? items, RatingSummaryDto? summary}) {
  final reviews = items ?? [buildReview(), buildReview(id: 'r-2', reviewerName: 'Moussa K.', rating: 4, comment: 'Bon.')];
  return LocationReviewsDto(
    summary: summary ??
        const RatingSummaryDto(average: 4.5, count: 2, distribution: {5: 1, 4: 1, 3: 0, 2: 0, 1: 0}),
    items: reviews,
    total: reviews.length,
  );
}

class FakeReviewRepository implements ReviewRepository {
  LocationReviewsDto reviews = buildReviews();
  Exception? error;
  final List<ReviewFilter> requestedFilters = [];

  @override
  Future<LocationReviewsDto> fetch(String locationId, ReviewFilter filter) async {
    requestedFilters.add(filter);
    if (error != null) throw error!;
    return reviews;
  }

  final List<(String, ReviewReportReason)> reports = [];
  Exception? reportError;

  @override
  Future<void> report(String reviewId, ReviewReportReason reason) async {
    if (reportError != null) throw reportError!;
    reports.add((reviewId, reason));
  }
}
