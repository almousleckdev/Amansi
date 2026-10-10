import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../payment/data/payment_status.dart';
import '../../data/order_dto.dart';
import '../providers/refund_orders_provider.dart';

class RefundStatusLabel extends ConsumerWidget {
  const RefundStatusLabel({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final status = ref.watch(refundStatusProvider(order.id)).valueOrNull;
    final (label, color) = switch (status) {
      PaymentStatus.refunded => (l10n.refundStatusRefunded, AmansiColors.success),
      PaymentStatus.refundFailed => (l10n.refundStatusProcessing, AmansiColors.textMuted),
      _ => (l10n.refundStatusPending, AmansiColors.primary),
    };
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.refundAmountLabel(order.total.format(localeName)),
            style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color),
        ),
      ],
    );
  }
}
