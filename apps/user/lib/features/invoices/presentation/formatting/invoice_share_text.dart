import 'package:intl/intl.dart';

import '../../../../core/money/discount_line_label.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';

String invoiceShareText(AppLocalizations l10n, OrderDto order, String localeName) {
  final deliveredAt = order.deliveredAt ?? order.placedAt;
  final date = DateFormat.yMMMd(localeName).format(deliveredAt.toLocal());
  final lines = [
    for (final line in order.lines) '${line.quantity} x ${line.productName}  ${line.lineTotal.format(localeName)}',
  ];
  return [
    l10n.invoiceNumber(order.reference),
    order.business.displayName,
    l10n.invoiceDeliveredOn(date),
    '',
    ...lines,
    '',
    '${l10n.cartSubtotalLabel}: ${order.subtotal.format(localeName)}',
    '${l10n.checkoutDeliveryFeeLabel}: ${order.deliveryFee.format(localeName)}',
    '${l10n.checkoutServiceFeeLabel}: ${order.serviceFee.format(localeName)}',
    for (final discount in order.discounts)
      '${discountLineLabel(l10n, discount)}: ${(discount.amount * -1).format(localeName)}',
    '${l10n.checkoutTotalLabel}: ${order.total.format(localeName)}',
  ].join('\n');
}
