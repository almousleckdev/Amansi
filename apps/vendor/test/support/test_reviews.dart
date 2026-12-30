import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:vendor_app/features/reviews/data/vendor_review.dart';

import 'test_orders.dart';

VendorReview testReview(
  String id, {
  String name = 'Moussa K.',
  int rating = 4,
  String? comment = 'Bon repas',
  String? reply,
  bool hidden = false,
  bool reported = false,
}) => VendorReview(
  review: ReviewDto(
    id: id,
    reviewerName: name,
    rating: rating,
    comment: comment,
    createdAt: noon.subtract(const Duration(days: 2)),
    reply: reply == null ? null : ReviewReplyDto(body: reply, repliedAt: noon),
  ),
  locationName: 'Badala',
  hidden: hidden,
  reported: reported,
);
