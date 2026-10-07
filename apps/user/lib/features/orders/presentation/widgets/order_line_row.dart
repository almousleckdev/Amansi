import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_line_dto.dart';
import 'order_line_image.dart';

class OrderLineRow extends StatelessWidget {
  const OrderLineRow({super.key, required this.line, required this.localeName});

  final OrderLineDto line;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderLineImage(url: line.imageUrl),
          const SizedBox(width: AmansiSpacing.s + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${line.quantity} × ${line.productName}',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                ),
                if (line.options.isNotEmpty)
                  Text(line.options.join(', '), style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                Text(
                  l10n.orderDetailsQuantityPrice(line.quantity, line.unitPrice.format(localeName)),
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(line.lineTotal.format(localeName), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
