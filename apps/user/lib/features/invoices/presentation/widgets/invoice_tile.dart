import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../orders/data/order_dto.dart';
import '../../../orders/presentation/widgets/order_item_thumbnails.dart';

class InvoiceTile extends StatelessWidget {
  const InvoiceTile({super.key, required this.order, required this.onOpen});

  final OrderDto order;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final date = DateFormat.yMMMd(localeName).format((order.deliveredAt ?? order.placedAt).toLocal());
    return AmansiTappable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AmansiColors.shimmerBase),
        ),
        child: Row(
          children: [
            AmansiAvatar(
              imageUrl: order.business.logoUrl,
              size: 40,
              backgroundColor: AmansiColors.surfaceMuted,
              placeholder: AmansiIcons.restaurant,
            ),
            const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.business.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.invoiceNumber(order.reference)} · $date',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                  ),
                  const SizedBox(height: AmansiSpacing.s),
                  OrderItemThumbnails(lines: order.lines, size: 32),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            Text(order.total.format(localeName), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
