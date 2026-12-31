import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/vendor_order.dart';
import '../open_order_details.dart';

class ClosedOrderRow extends StatelessWidget {
  const ClosedOrderRow({super.key, required this.order, required this.subtitle});

  final VendorOrder order;
  final String subtitle;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: () => openOrderDetails(context, order),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [order.shortCode, ?order.customer?.name].join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          Text(
            order.subtotal.format(AppLocalizations.of(context).localeName),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
        ],
      ),
    ),
  );
}
