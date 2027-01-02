import 'package:flutter/widgets.dart';

import '../review_kind.dart';
import '../review_report_reason.dart';
import 'english_review_strings.dart';
import 'french_review_strings.dart';

abstract class ReviewStrings {
  const ReviewStrings();

  static ReviewStrings of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? const EnglishReviewStrings() : const FrenchReviewStrings();

  String get restaurantReply;

  String kind(ReviewKind kind);

  String get food;

  String get service;

  String get atmosphere;
  String get reportAction;
  String get reportTitle;
  String get cancel;
  String get reportSent;

  String reportReason(ReviewReportReason reason);
  String count(int count);
  String get today;
  String daysAgo(int count);
  String weeksAgo(int count);
  String monthsAgo(int count);
  String yearsAgo(int count);

  String age(DateTime moment, DateTime now) {
    final days = now.difference(moment).inDays;
    if (days < 1) return today;
    if (days < 7) return daysAgo(days);
    if (days < 30) return weeksAgo(days ~/ 7);
    if (days < 365) return monthsAgo(days ~/ 30);
    return yearsAgo(days ~/ 365);
  }
}
