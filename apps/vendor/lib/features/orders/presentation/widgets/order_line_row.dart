import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_line.dart';

class OrderLineRow extends StatelessWidget {
  const OrderLineRow({super.key, required this.line, this.showPrice = false, this.showImage = false});

  static const _imageSize = 48.0;
  static const _quantityWidth = 32.0;

  final OrderLine line;
  final bool showPrice;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showImage) ...[
            AmansiImageTile(url: line.imageUrl, size: _imageSize, placeholder: AmansiIcons.restaurant),
            const SizedBox(width: AmansiSpacing.s),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: _quantityWidth),
            child: Text(
              l10n.lineQuantity(line.quantity),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AmansiColors.primarySoft),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                if (line.options.isNotEmpty)
                  Text(line.options.join(', '), style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          if (showPrice) ...[
            const SizedBox(width: AmansiSpacing.s),
            Text(line.lineTotal.formatAmount(l10n.localeName), style: const TextStyle(fontSize: 14)),
          ],
        ],
      ),
    );
  }
}
