import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../money/presentation/widgets/money_sections.dart';
import '../../data/customer_details.dart';
import '../providers/customer_details_provider.dart';

class CustomerDetailsScreen extends ConsumerWidget {
  const CustomerDetailsScreen({super.key, required this.customerId, required this.firstName});

  final String customerId;
  final String? firstName;

  List<Widget> _sections(AppLocalizations l10n, CustomerDetails details) => [
    AmansiSectionCard(
      title: l10n.customerYearTitle,
      child: Column(
        children: [
          AmansiFactTiles(
            facts: [
              AmansiFact(label: l10n.deliveriesLabel, value: '${details.deliveries}'),
              AmansiFact(label: l10n.tableVisitsLabel, value: '${details.tableVisits}'),
            ],
          ),
          const SizedBox(height: AmansiSpacing.s),
          AmansiFactRow(
            label: l10n.lastVisitFact,
            value: DateFormat.MMMMd(l10n.localeName).format(operatingTime(details.lastVisitAt)),
          ),
          if (details.favouriteDish case final dish?) AmansiFactRow(label: l10n.favouriteDishFact, value: dish),
          AmansiFactRow(label: l10n.missedBookingsFact, value: '${details.missedBookings}'),
        ],
      ),
    ),
    if (details.giftReady) AmansiOfferStrip(icon: AmansiIcons.gift, title: l10n.giftReadyTag),
    if (details.card case final card?)
      AmansiStampCard(
        title: l10n.loyaltyTitle,
        countLabel: l10n.stampsCount(card.visits, card.visitsNeeded),
        stamps: card.visits,
        stampsNeeded: card.visitsNeeded,
      ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = customerDetailsProvider(customerId);
    return Scaffold(
      backgroundColor: AmansiColors.surfaceMuted,
      appBar: AmansiAppBar(title: firstName ?? l10n.unknownCustomer),
      body: MoneySections(
        answer: ref.watch(provider),
        onRetry: () => ref.invalidate(provider),
        onRefresh: () => ref.refresh(provider.future),
        sections: (details) => _sections(l10n, details),
      ),
    );
  }
}
