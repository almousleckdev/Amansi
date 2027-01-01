import 'package:flutter/widgets.dart';

import '../../../../core/widgets/closed_row.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import '../open_order_details.dart';

class ClosedOrderRow extends StatelessWidget {
  const ClosedOrderRow({super.key, required this.order, required this.subtitle});

  final VendorOrder order;
  final String subtitle;

  @override
  Widget build(BuildContext context) => ClosedRow(
    title: [order.shortCode, ?order.customer?.name].join(', '),
    subtitle: subtitle,
    amount: order.subtotal.format(AppLocalizations.of(context).localeName),
    onTap: () => openOrderDetails(context, order),
  );
}
