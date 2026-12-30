import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';

class OrderFacts extends ConsumerWidget {
  const OrderFacts({super.key, required this.order});

  final VendorOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    return AmansiSectionCard(
      child: Column(
        children: [
          AmansiFactRow(label: l10n.referenceFact, value: order.reference),
          AmansiFactRow(label: l10n.restaurantTabLabel, value: order.locationName),
          for (final (label, moment) in [
            (l10n.paidFact, order.paidAt),
            (l10n.statusAccepted, order.acceptedAt),
            (l10n.preparingFact, order.preparingAt),
            (l10n.statusReady, order.readyAt),
            (l10n.statusDelivered, order.deliveredAt),
            (l10n.statusRejected, order.rejectedAt),
            (l10n.statusCancelled, order.cancelledAt),
          ])
            if (moment != null) AmansiFactRow(label: label, value: amansiMomentLabel(context, moment, now)),
        ],
      ),
    );
  }
}
