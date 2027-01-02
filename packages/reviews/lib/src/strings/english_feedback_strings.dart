import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

import 'feedback_strings.dart';

class EnglishFeedbackStrings extends FeedbackStrings {
  const EnglishFeedbackStrings();

  @override
  String title(FeedbackKind kind) => switch (kind) {
    FeedbackKind.issue => 'Report a problem',
    FeedbackKind.improvement => 'Suggest an improvement',
    FeedbackKind.review => 'Rate Naddina',
  };

  @override
  String hint(FeedbackKind kind) => switch (kind) {
    FeedbackKind.issue => 'Describe what went wrong',
    FeedbackKind.improvement => 'Describe your idea',
    FeedbackKind.review => 'Add a comment (optional)',
  };

  @override
  String get send => 'Send';

  @override
  String get sent => 'Thank you. Your message reached the Naddina team.';
}
