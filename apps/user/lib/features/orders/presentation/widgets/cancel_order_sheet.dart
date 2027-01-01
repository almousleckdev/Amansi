import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

const _maxReasonLength = 200;

Future<String?> showCancelOrderSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAmansiReasonSheet(
    context: context,
    title: l10n.trackingCancelTitle,
    message: l10n.trackingCancelMessage,
    reasons: [
      l10n.orderReasonChangedMind,
      l10n.orderReasonOrderedByMistake,
      l10n.orderReasonWrongAddress,
      l10n.orderReasonTooLong,
    ],
    otherReason: l10n.otherReasonLabel,
    hintText: l10n.orderCancelReasonHint,
    maxLength: _maxReasonLength,
    submitLabel: l10n.trackingCancelConfirm,
    dismissLabel: l10n.trackingKeepOrder,
  );
}
