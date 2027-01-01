import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';

import 'review_filter.dart';
import 'vendor_review.dart';

abstract interface class ReviewRepository {
  Future<ApiPage<VendorReview>> list(ReviewFilter filter, {required int page, required int size});

  Future<RatingSummaryDto> summary();

  Future<ReviewReplyDto> reply(String reviewId, String body);

  Future<void> report(String reviewId, ReviewReportReason reason);
}
