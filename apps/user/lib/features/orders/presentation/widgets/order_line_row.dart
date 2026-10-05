import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../data/order_dto.dart';

class OrderLineRow extends StatelessWidget {
  const OrderLineRow({super.key, required this.line, required this.localeName});

  final OrderLineDto line;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${line.quantity} × ${line.productName}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                if (line.options.isNotEmpty)
                  Text(line.options.join(', '), style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(line.lineTotal.format(localeName), style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
