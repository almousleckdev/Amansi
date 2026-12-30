import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/short_order_code.dart';
import '../../data/order_delivery.dart';
import '../delivery_status_look.dart';

class DeliveryCard extends ConsumerWidget {
  const DeliveryCard({super.key, required this.delivery, required this.onTap});

  final OrderDelivery delivery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rider = delivery.riderFirstName;
    return AmansiTappable(
      onTap: onTap,
      child: AmansiSectionCard(
        title: l10n.orderTitle(shortOrderCode(delivery.orderReference)),
        subtitle: amansiMomentLabel(context, delivery.createdAt, ref.watch(clockProvider)()),
        trailing: AmansiStatusPill(label: delivery.status.label(l10n), tone: delivery.status.tone),
        child: Column(
          children: [
            if (rider != null) AmansiFactRow(label: l10n.riderTitle, value: rider),
            AmansiFactRow(label: l10n.deliveryDestination, value: delivery.destination),
            AmansiFactRow(label: l10n.deliveryDistance, value: distanceLabel(delivery.distanceMeters, l10n.localeName)),
          ],
        ),
      ),
    );
  }
}
