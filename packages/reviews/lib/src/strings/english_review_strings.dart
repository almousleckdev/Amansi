import '../review_kind.dart';
import '../review_report_reason.dart';
import 'review_strings.dart';

class EnglishReviewStrings extends ReviewStrings {
  const EnglishReviewStrings();

  @override
  String get restaurantReply => 'Reply from the restaurant';

  @override
  String kind(ReviewKind kind) => switch (kind) {
    ReviewKind.delivery => 'Delivery',
    ReviewKind.onSite => 'At the restaurant',
  };

  @override
  String get food => 'Food';

  @override
  String get service => 'Service';

  @override
  String get atmosphere => 'Atmosphere';

  @override
  String get reportAction => 'Report';

  @override
  String get reportTitle => 'Why are you reporting this review?';

  @override
  String get cancel => 'Cancel';

  @override
  String get reportSent => 'Thank you. We will look at this review.';

  @override
  String reportReason(ReviewReportReason reason) => switch (reason) {
    ReviewReportReason.spam => 'Spam or advertising',
    ReviewReportReason.offensive => 'Offensive or abusive',
    ReviewReportReason.fake => 'Not a real customer',
    ReviewReportReason.privacy => 'Shares private information',
    ReviewReportReason.other => 'Something else',
  };

  @override
  String count(int count) => switch (count) {
    0 => 'No reviews',
    1 => '1 review',
    _ => '$count reviews',
  };

  @override
  String get today => 'Today';

  @override
  String daysAgo(int count) => count == 1 ? '1 day ago' : '$count days ago';

  @override
  String weeksAgo(int count) => count == 1 ? '1 week ago' : '$count weeks ago';

  @override
  String monthsAgo(int count) => count == 1 ? '1 month ago' : '$count months ago';

  @override
  String yearsAgo(int count) => count == 1 ? '1 year ago' : '$count years ago';
}
