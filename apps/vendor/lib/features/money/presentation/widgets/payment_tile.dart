import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/short_order_code.dart';
import '../../data/order_payment.dart';
import '../../data/payment_status.dart';
import '../payment_words.dart';

class PaymentTile extends ConsumerWidget {
  const PaymentTile({super.key, required this.payment, required this.onTap});

  final OrderPayment payment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final paid = payment.status == PaymentStatus.captured;
    final reference = payment.orderReference;
    return AmansiAmountTile(
      icon: paid ? AmansiIcons.wallet : AmansiIcons.refresh,
      title: reference == null ? l10n.unknownOrderTitle : l10n.orderTitle(shortOrderCode(reference)),
      details: [
        amansiMomentLabel(context, payment.paidAt, ref.watch(clockProvider)()),
        l10n.customerPaidDetail(payment.charged.format(l10n.localeName)),
      ],
      amount: payment.share.format(l10n.localeName),
      amountColor: paid ? AmansiColors.textPrimary : AmansiColors.textMuted,
      status: payment.status.label(l10n),
      statusColor: paid ? AmansiColors.messageSuccess : AmansiColors.textMuted,
      onTap: onTap,
    );
  }
}
