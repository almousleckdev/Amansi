import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/subscription_payment.dart';
import '../../../../core/widgets/muted_note.dart';

class SubscriptionPaymentsCard extends StatelessWidget {
  const SubscriptionPaymentsCard({super.key, required this.payments});

  final List<SubscriptionPayment> payments;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String date(DateTime moment) => DateFormat.yMMMd(l10n.localeName).format(operatingTime(moment));
    return AmansiSectionCard(
      title: l10n.subscriptionPaymentsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (payments.isEmpty) MutedNote(l10n.noSubscriptionPayments),
          for (final payment in payments)
            AmansiAmountTile(
              key: ValueKey(payment.id),
              icon: AmansiIcons.calendar,
              title: l10n.monthsCount(payment.months),
              details: [
                l10n.coveredPeriod(date(payment.periodStart), date(payment.periodEnd)),
                l10n.receivedOn(date(payment.paidAt)),
                l10n.paymentReference(payment.reference),
              ],
              amount: payment.amount.format(l10n.localeName),
            ),
        ],
      ),
    );
  }
}
