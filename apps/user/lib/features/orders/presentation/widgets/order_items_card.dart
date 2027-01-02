import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../core/money/amount_row.dart';
import '../../../../core/money/discount_line_label.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import 'order_line_row.dart';

class OrderItemsCard extends StatelessWidget {
  const OrderItemsCard({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return Container(
      padding: const EdgeInsets.all(AmansiSpacing.m),
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(order.business.displayName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: AmansiSpacing.s),
          const AmansiDivider(),
          for (final line in order.lines) OrderLineRow(line: line, localeName: localeName),
          const AmansiDivider(),
          const SizedBox(height: AmansiSpacing.s),
          AmountRow(label: l10n.cartSubtotalLabel, money: order.subtotal, localeName: localeName),
          AmountRow(label: l10n.checkoutDeliveryFeeLabel, money: order.deliveryFee, localeName: localeName),
          AmountRow(label: l10n.checkoutServiceFeeLabel, money: order.serviceFee, localeName: localeName),
          for (final discount in order.discounts)
            AmountRow(label: discountLineLabel(l10n, discount), money: discount.amount * -1, localeName: localeName),
          AmountRow(label: l10n.checkoutTotalLabel, money: order.total, localeName: localeName, strong: true),
        ],
      ),
    );
  }
}
