import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'review_report_reason.dart';
import 'strings/review_strings.dart';

Future<ReviewReportReason?> chooseReviewReportReason(BuildContext context) {
  final strings = ReviewStrings.of(context);
  return showAmansiChoiceSheet<ReviewReportReason>(
    context: context,
    title: strings.reportTitle,
    cancelLabel: strings.cancel,
    choices: [
      for (final reason in ReviewReportReason.values) AmansiChoice(value: reason, label: strings.reportReason(reason)),
    ],
  );
}
