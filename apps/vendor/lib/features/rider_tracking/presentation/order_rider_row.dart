import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'order_rider_provider.dart';
import 'rider_step_label.dart';

class OrderRiderRow extends ConsumerWidget {
  const OrderRiderRow({super.key, required this.orderId, required this.code});

  static const _pictureSize = 48.0;

  final String orderId;
  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lookup = ref.watch(orderRiderProvider(orderId));
    if (lookup.isLoading && !lookup.hasValue) return const ShimmerBox(width: double.infinity, height: _pictureSize);
    final rider = lookup.valueOrNull;
    if (rider == null) {
      return Text(
        lookup.hasError ? l10n.riderUnavailableMessage : l10n.riderNotAssignedMessage,
        style: const TextStyle(fontSize: 14, color: AmansiColors.textMuted),
      );
    }
    final waiting = rider.status == DeliveryStatus.arrivedAtVendor;
    return Row(
      children: [
        const AmansiRiderPicture(size: _pictureSize),
        const SizedBox(width: AmansiSpacing.s),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rider.firstName ?? l10n.riderTitle,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              Text(
                riderStepLabel(l10n, rider.status),
                style: TextStyle(fontSize: 13, color: waiting ? AmansiColors.success : AmansiColors.textMuted),
              ),
              if (waiting) Text(l10n.handoverMessage(code), style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}
