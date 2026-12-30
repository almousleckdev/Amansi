import 'package:amansi_application_form/amansi_application_form.dart';
import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../providers/rider_onboarding_state.dart';
import 'application_outcome.dart';

class ApplicationStatusView extends StatelessWidget {
  const ApplicationStatusView({super.key, required this.onboarding});

  static const _restricted = {'REJECTED', 'SUSPENDED', 'DEACTIVATED'};

  final RiderOnboardingState onboarding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = onboarding.accountStatus;
    final reason = onboarding.statusReason;
    final outcome = ApplicationOutcome.of(l10n, status: status, reason: reason);
    return AmansiStatusNotice(
      icon: outcome.icon,
      color: outcome.color,
      title: outcome.title,
      message: outcome.message,
      details: [
        if (!_restricted.contains(status))
          ApplicationProgressCard(approved: status == 'APPROVED')
        else if (reason != null)
          AmansiReasonCard(title: l10n.onbReasonTitle, reason: reason),
        if (status == 'REJECTED' && !onboarding.canResubmit) ...[
          const SizedBox(height: AmansiSpacing.m),
          Text(
            l10n.resubmitFinalDecisionNote,
            style: const TextStyle(color: AmansiColors.textMuted, fontSize: 13, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
