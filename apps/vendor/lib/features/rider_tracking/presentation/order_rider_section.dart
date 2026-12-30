import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'live_rider_card.dart';
import 'order_rider_provider.dart';

class OrderRiderSection extends ConsumerWidget {
  const OrderRiderSection({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lookup = ref.watch(orderRiderProvider(orderId));
    final rider = lookup.valueOrNull;
    if (rider != null) return LiveRiderCard(orderId: orderId, rider: rider);
    if (lookup.isLoading && !lookup.hasValue) return const ShimmerCard();
    return AmansiSectionCard(
      title: l10n.riderTitle,
      child: Text(
        lookup.hasError ? l10n.riderUnavailableMessage : l10n.riderNotAssignedMessage,
        style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
      ),
    );
  }
}
