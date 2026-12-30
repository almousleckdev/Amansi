import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../data/business_status.dart';
import '../data/vendor_account.dart';

class BusinessStatusNotice extends StatelessWidget {
  const BusinessStatusNotice({super.key, required this.account});

  final VendorAccount account;

  Widget _refusal({
    required AppLocalizations l10n,
    required AmansiIconData icon,
    required String title,
    required String message,
    String? reason,
    String? next,
  }) => AmansiStatusNotice(
    icon: icon,
    color: AmansiColors.danger,
    title: title,
    message: message,
    details: [
      if (reason != null) AmansiReasonCard(title: l10n.reasonTitle, reason: reason),
      if (next != null) ...[
        const SizedBox(height: AmansiSpacing.m),
        Text(
          next,
          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
          textAlign: TextAlign.center,
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = account.businessName;
    return switch (account.status) {
      BusinessStatus.pendingReview || BusinessStatus.active => AmansiStatusNotice(
        icon: AmansiIcons.waiting,
        color: AmansiColors.primary,
        title: l10n.waitingTitle,
        message: l10n.waitingMessage(name),
        details: const [ApplicationProgressCard(approved: false)],
      ),
      BusinessStatus.rejected => _refusal(
        l10n: l10n,
        icon: AmansiIcons.close,
        title: l10n.rejectedTitle,
        message: l10n.rejectedMessage(name),
        reason: account.rejectionReason,
        next: account.canResubmit ? l10n.resubmitMessage : l10n.finalDecisionMessage,
      ),
      BusinessStatus.suspended => _refusal(
        l10n: l10n,
        icon: AmansiIcons.pause,
        title: l10n.suspendedTitle,
        message: l10n.suspendedMessage(name),
        reason: account.statusReason,
      ),
      BusinessStatus.deactivated => _refusal(
        l10n: l10n,
        icon: AmansiIcons.blocked,
        title: l10n.deactivatedTitle,
        message: l10n.deactivatedMessage(name),
        reason: account.statusReason,
      ),
      BusinessStatus.deleted => _refusal(
        l10n: l10n,
        icon: AmansiIcons.blocked,
        title: l10n.deletedTitle,
        message: l10n.deletedMessage(name),
      ),
    };
  }
}
