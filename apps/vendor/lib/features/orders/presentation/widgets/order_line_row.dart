import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_line.dart';

class OrderLineRow extends StatelessWidget {
  const OrderLineRow({super.key, required this.line, this.showPrice = false, this.showImage = false});

  final OrderLine line;
  final bool showPrice;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AmansiDishLine(
      quantity: l10n.lineQuantity(line.quantity),
      name: line.productName,
      options: line.options,
      price: showPrice ? line.lineTotal.formatAmount(l10n.localeName) : null,
      imageUrl: line.imageUrl,
      showImage: showImage,
    );
  }
}
