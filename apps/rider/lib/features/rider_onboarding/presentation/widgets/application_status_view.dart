import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/rider_onboarding_state.dart';
import 'application_outcome.dart';
import 'application_progress_card.dart';
import 'rejection_reason_card.dart';

class ApplicationStatusView extends StatelessWidget {
  const ApplicationStatusView({super.key, required this.onboarding});

  static const _symbolSize = 88.0;
  static const _restricted = {'REJECTED', 'SUSPENDED', 'DEACTIVATED'};

  final RiderOnboardingState onboarding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = onboarding.accountStatus;
    final reason = onboarding.statusReason;
    final outcome = ApplicationOutcome.of(l10n, status: status, reason: reason);
    return Column(
      children: [
        AmansiNoticeSymbol(icon: outcome.icon, color: outcome.color, size: _symbolSize),
        const SizedBox(height: AmansiSpacing.l),
        Text(
          outcome.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AmansiColors.textPrimary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AmansiSpacing.s),
        Text(
          outcome.message,
          style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AmansiSpacing.l),
        if (!_restricted.contains(status))
          ApplicationProgressCard(approved: status == 'APPROVED')
        else if (reason != null)
          RejectionReasonCard(title: l10n.onbReasonTitle, reason: reason),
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
