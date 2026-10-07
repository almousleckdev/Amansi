import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../orders/data/order_line_dto.dart';
import '../../../orders/presentation/widgets/order_line_image.dart';

class InvoiceLineRow extends StatelessWidget {
  const InvoiceLineRow({super.key, required this.line, required this.localeName});

  final OrderLineDto line;
  final String localeName;

  @override
  Widget build(BuildContext context) {
    final options = line.options.isEmpty ? null : line.options.join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderLineImage(url: line.imageUrl, size: 40),
          const SizedBox(width: AmansiSpacing.s + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${line.quantity} × ${line.productName}', style: const TextStyle(fontSize: 14)),
                if (options != null)
                  Text(options, style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted)),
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
