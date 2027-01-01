import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_table_orders/amansi_table_orders.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';

class ReceiptDishRow extends StatelessWidget {
  const ReceiptDishRow({super.key, required this.dish});

  final TableDish dish;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dish.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                if (dish.options.isNotEmpty)
                  Text(dish.options.join(', '), style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
                Text(
                  '${dish.quantity} × ${dish.unitPrice.formatAmount(locale)}',
                  style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(dish.total.formatAmount(locale), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
