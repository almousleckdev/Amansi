import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/providers/external_actions_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';
import '../formatting/invoice_share_text.dart';
import '../widgets/invoice_amount_row.dart';
import '../widgets/invoice_line_row.dart';

class InvoiceScreen extends ConsumerWidget {
  const InvoiceScreen({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final date = DateFormat.yMMMd(localeName).format((order.deliveredAt ?? order.placedAt).toLocal());
    return Scaffold(
      backgroundColor: AmansiColors.surface,
      appBar: AmansiAppBar(title: l10n.invoiceTitle),
      body: ListView(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        children: [
          Container(
            padding: const EdgeInsets.all(AmansiSpacing.m),
            decoration: BoxDecoration(
              color: AmansiColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AmansiColors.shimmerBase),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AmansiAvatar(
                      imageUrl: order.business.logoUrl,
                      size: 48,
                      backgroundColor: AmansiColors.surfaceMuted,
                      placeholder: AmansiIcons.restaurant,
                    ),
                    const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.business.displayName,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.invoiceNumber(order.reference),
                            style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                          ),
                          Text(
                            l10n.invoiceDeliveredOn(date),
                            style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AmansiSpacing.m),
                const AmansiDivider(),
                const SizedBox(height: AmansiSpacing.s),
                Text(l10n.invoiceItemsTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                for (final line in order.lines) InvoiceLineRow(line: line, localeName: localeName),
                const SizedBox(height: AmansiSpacing.s),
                const AmansiDivider(),
                const SizedBox(height: AmansiSpacing.s),
                InvoiceAmountRow(label: l10n.cartSubtotalLabel, money: order.subtotal, localeName: localeName),
                InvoiceAmountRow(
                  label: l10n.checkoutDeliveryFeeLabel,
                  money: order.deliveryFee,
                  localeName: localeName,
                ),
                InvoiceAmountRow(label: l10n.checkoutServiceFeeLabel, money: order.serviceFee, localeName: localeName),
                for (final discount in order.discounts)
                  InvoiceAmountRow(label: discount.label, money: discount.amount * -1, localeName: localeName),
                InvoiceAmountRow(
                  label: l10n.checkoutTotalLabel,
                  money: order.total,
                  localeName: localeName,
                  strong: true,
                ),
                const SizedBox(height: AmansiSpacing.s),
                const AmansiDivider(),
                const SizedBox(height: AmansiSpacing.s),
                Text(l10n.invoiceDeliveredTo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(order.delivery.fullAddress, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: AmansiSpacing.m),
          AmansiButton(
            label: l10n.invoiceShareAction,
            onPressed: () => ref.read(externalActionsProvider).share(invoiceShareText(l10n, order, localeName)),
          ),
        ],
      ),
    );
  }
}
