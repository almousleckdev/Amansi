import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import 'english_feedback_strings.dart';
import 'french_feedback_strings.dart';

abstract class FeedbackStrings {
  const FeedbackStrings();

  static FeedbackStrings of(BuildContext context) => Localizations.localeOf(context).languageCode == 'en'
      ? const EnglishFeedbackStrings()
      : const FrenchFeedbackStrings();

  String title(FeedbackKind kind);
  String hint(FeedbackKind kind);
  String get send;
  String get sent;
}
