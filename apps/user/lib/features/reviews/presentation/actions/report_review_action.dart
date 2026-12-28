import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_error_localizer.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/providers/network_providers.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/review_report_reason.dart';

Future<void> reportReview(BuildContext context, WidgetRef ref, String reviewId) async {
  final l10n = AppLocalizations.of(context);
  final reason = await showAmansiChoiceSheet<ReviewReportReason>(
    context: context,
    title: l10n.reviewReportTitle,
    cancelLabel: l10n.reviewReportCancel,
    choices: [
      AmansiChoice(value: ReviewReportReason.spam, label: l10n.reviewReportSpam),
      AmansiChoice(value: ReviewReportReason.offensive, label: l10n.reviewReportOffensive),
      AmansiChoice(value: ReviewReportReason.fake, label: l10n.reviewReportFake),
      AmansiChoice(value: ReviewReportReason.privacy, label: l10n.reviewReportPrivacy),
      AmansiChoice(value: ReviewReportReason.other, label: l10n.reviewReportOther),
    ],
  );
  if (reason == null || !context.mounted) return;
  try {
    await ref.read(reviewRepositoryProvider).report(reviewId, reason);
    if (context.mounted) showAmansiMessage(context, l10n.reviewReportDone, tone: AmansiMessageTone.success);
  } on ApiException catch (error) {
    if (context.mounted) showAmansiMessage(context, localizeApiError(context, error), tone: AmansiMessageTone.error);
  }
}
