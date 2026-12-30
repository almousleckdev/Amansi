import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:vendor_app/core/state/api_page.dart';
import 'package:vendor_app/features/reviews/data/review_filter.dart';
import 'package:vendor_app/features/reviews/data/review_repository.dart';
import 'package:vendor_app/features/reviews/data/vendor_review.dart';

import 'test_orders.dart';

class FakeReviewRepository implements ReviewRepository {
  List<VendorReview> reviews = [];
  RatingSummaryDto rating = const RatingSummaryDto(average: 4.6, count: 12, distribution: {5: 8, 4: 4});
  ApiException? listFailure;
  ApiException? actionFailure;
  final List<String> actions = [];
  int lists = 0;

  @override
  Future<ApiPage<VendorReview>> list(ReviewFilter filter, {required int page, required int size}) async {
    lists++;
    if (listFailure case final failure?) throw failure;
    final found = reviews
        .where(
          (entry) => switch (filter) {
            ReviewFilter.all => true,
            ReviewFilter.unanswered => entry.review.reply == null,
            ReviewFilter.answered => entry.review.reply != null,
          },
        )
        .toList();
    return ApiPage(items: found.skip(page * size).take(size).toList(), page: page, size: size, total: found.length);
  }

  @override
  Future<RatingSummaryDto> summary() async {
    if (listFailure case final failure?) throw failure;
    return rating;
  }

  @override
  Future<ReviewReplyDto> reply(String reviewId, String body) async {
    if (actionFailure case final failure?) throw failure;
    actions.add('reply $reviewId $body');
    return ReviewReplyDto(body: body, repliedAt: noon);
  }

  @override
  Future<void> report(String reviewId, ReviewReportReason reason) async {
    if (actionFailure case final failure?) throw failure;
    actions.add('report $reviewId ${reason.apiValue}');
  }
}
