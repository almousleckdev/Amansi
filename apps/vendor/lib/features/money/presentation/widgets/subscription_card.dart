import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/subscription.dart';
import '../../data/subscription_status.dart';
import 'headline_amount.dart';
import '../../../../core/widgets/muted_note.dart';

class SubscriptionCard extends StatelessWidget {
  const SubscriptionCard({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String date(DateTime moment) => DateFormat.yMMMMd(l10n.localeName).format(operatingTime(moment));
    final deadline = date(subscription.graceEndsAt);
    final (label, tone, explanation) = switch (subscription.status) {
      SubscriptionStatus.current => (l10n.subscriptionCurrent, AmansiStatusTone.positive, null),
      SubscriptionStatus.grace => (
        l10n.subscriptionDue,
        AmansiStatusTone.warning,
        l10n.subscriptionDueMessage(deadline),
      ),
      SubscriptionStatus.lapsed => (l10n.subscriptionLapsed, AmansiStatusTone.negative, l10n.subscriptionLapsedMessage),
    };
    return AmansiSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AmansiStatusPill(label: label, tone: tone),
          const SizedBox(height: AmansiSpacing.s),
          HeadlineAmount(label: l10n.monthlyFeeLabel, amount: subscription.monthlyFee),
          if (explanation != null) MutedNote(explanation),
          const SizedBox(height: AmansiSpacing.s),
          AmansiFactRow(label: l10n.nextPaymentFact, value: date(subscription.dueAt)),
          AmansiFactRow(label: l10n.suspendedAfterFact, value: deadline),
        ],
      ),
    );
  }
}
