import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import 'order_amount_row.dart';
import 'order_details_header.dart';
import 'order_details_heading.dart';
import 'order_details_separator.dart';
import 'order_details_timeline.dart';
import 'order_line_row.dart';

Future<void> showOrderDetailsDialog(BuildContext context, OrderDto order) {
  return showAmansiContentDialog(
    context: context,
    builder: (_) => OrderDetailsDialog(order: order),
  );
}

class OrderDetailsDialog extends StatelessWidget {
  const OrderDetailsDialog({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    final note = order.delivery.note;
    final recipient = [
      order.delivery.recipientName,
      if (order.delivery.recipientPhone != null) maskedLocalDigits(order.delivery.recipientPhone!),
    ].whereType<String>().join('   ');
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: DefaultTextStyle.merge(
        style: const TextStyle(decoration: TextDecoration.none, fontWeight: FontWeight.w400),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AmansiSpacing.l - 8,
                AmansiSpacing.l - 8,
                AmansiSpacing.l - 8,
                AmansiSpacing.l,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Text(
                      l10n.paymentOrderDetails,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: AmansiSpacing.m),
                  OrderDetailsHeader(order: order),
                  const OrderDetailsSeparator(),
                  OrderDetailsHeading(l10n.orderDetailsItems),
                  for (final line in order.lines) OrderLineRow(line: line, localeName: localeName),
                  const OrderDetailsSeparator(),
                  OrderDetailsHeading(l10n.orderDetailsDeliveryAddress),
                  const SizedBox(height: AmansiSpacing.s),
                  Text(order.delivery.fullAddress, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                  if (recipient.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(recipient, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                    ),
                  const OrderDetailsSeparator(),
                  OrderDetailsHeading(l10n.orderDetailsRestaurant),
                  const SizedBox(height: AmansiSpacing.s),
                  Text(
                    [
                      '${order.business.displayName} · ${order.location.name}',
                      if (order.location.phoneNumber != null) order.location.phoneNumber!,
                    ].join('\n'),
                    style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14, height: 1.4),
                  ),
                  const OrderDetailsSeparator(),
                  OrderDetailsHeading(l10n.orderDetailsTimeline),
                  const SizedBox(height: AmansiSpacing.s),
                  OrderDetailsTimeline(order: order),
                  const OrderDetailsSeparator(),
                  OrderDetailsHeading(l10n.orderDetailsAmounts),
                  const SizedBox(height: AmansiSpacing.s),
                  OrderAmountRow(label: l10n.cartSubtotalLabel, money: order.subtotal, localeName: localeName),
                  OrderAmountRow(
                    label: l10n.checkoutDeliveryFeeLabel,
                    money: order.deliveryFee,
                    localeName: localeName,
                  ),
                  OrderAmountRow(label: l10n.checkoutServiceFeeLabel, money: order.serviceFee, localeName: localeName),
                  for (final discount in order.discounts)
                    OrderAmountRow(label: discount.label, money: discount.amount * -1, localeName: localeName),
                  OrderAmountRow(
                    label: l10n.checkoutTotalLabel,
                    money: order.total,
                    localeName: localeName,
                    strong: true,
                  ),
                  if (note != null) ...[
                    const OrderDetailsSeparator(),
                    OrderDetailsHeading(l10n.orderDetailsNote),
                    const SizedBox(height: AmansiSpacing.s),
                    Text(note, style: const TextStyle(color: AmansiColors.textMuted, fontSize: 14)),
                  ],
                ],
              ),
            ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              top: AmansiSpacing.xs,
              end: AmansiSpacing.xs,
              child: AmansiIconButton(
                icon: AmansiIcons.close,
                color: AmansiColors.textMuted,
                tooltip: MaterialLocalizations.of(context).closeButtonLabel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
