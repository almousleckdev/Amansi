import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../application/booking_draft.dart';

Future<String?> showCancelBookingSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAmansiReasonSheet(
    context: context,
    title: l10n.bookingCancelTitle,
    message: l10n.bookingCancelMessage,
    reasons: [l10n.bookingReasonChangeOfPlans, l10n.bookingReasonFoundAnotherPlace, l10n.bookingReasonSomethingCameUp],
    otherReason: l10n.otherReasonLabel,
    hintText: l10n.bookingCancelReasonHint,
    maxLength: BookingDraft.maxReasonLength,
    submitLabel: l10n.bookingCancelAction,
    dismissLabel: l10n.bookingKeepAction,
  );
}
