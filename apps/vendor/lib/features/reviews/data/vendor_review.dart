import 'package:amansi_reviews/amansi_reviews.dart';

class VendorReview {
  const VendorReview({required this.review, required this.locationName, required this.hidden, required this.reported});

  factory VendorReview.fromJson(Map<String, dynamic> json) => VendorReview(
    review: ReviewDto.fromJson(json),
    locationName: json['locationName'] as String,
    hidden: json['hidden'] as bool,
    reported: json['reportedByYou'] as bool,
  );

  final ReviewDto review;
  final String locationName;
  final bool hidden;
  final bool reported;

  VendorReview withReply(ReviewReplyDto reply) =>
      VendorReview(review: review.withReply(reply), locationName: locationName, hidden: hidden, reported: reported);

  VendorReview markedReported() =>
      VendorReview(review: review, locationName: locationName, hidden: hidden, reported: true);
}
