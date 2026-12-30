import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_network/amansi_network.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/providers/network_providers.dart';

Future<void> reportReview(BuildContext context, WidgetRef ref, String reviewId) async {
  final reason = await chooseReviewReportReason(context);
  if (reason == null || !context.mounted) return;
  try {
    await ref.read(reviewRepositoryProvider).report(reviewId, reason);
    if (!context.mounted) return;
    showAmansiMessage(context, ReviewStrings.of(context).reportSent, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
