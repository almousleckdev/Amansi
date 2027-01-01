import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';
import '../../../orders/presentation/widgets/order_item_thumbnails.dart';
import 'receipt_tile.dart';

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({super.key, required this.order, required this.onOpen});

  final OrderDto order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final date = DateFormat.yMMMd(localeName).format((order.deliveredAt ?? order.placedAt).toLocal());
    return ReceiptTile(
      logoUrl: order.business.logoUrl,
      name: order.business.displayName,
      detail: '${l10n.invoiceNumber(order.reference)} · $date',
      total: order.total,
      onOpen: onOpen,
      child: OrderItemThumbnails(lines: order.lines, size: 32),
    );
  }
}
