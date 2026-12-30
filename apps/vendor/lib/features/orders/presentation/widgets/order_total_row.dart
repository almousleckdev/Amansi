import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';

class OrderTotalRow extends StatelessWidget {
  const OrderTotalRow({super.key, required this.order});

  final VendorOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(child: Text(l10n.dishesTotal, style: const TextStyle(fontSize: 14))),
        Text(order.subtotal.format(l10n.localeName), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
