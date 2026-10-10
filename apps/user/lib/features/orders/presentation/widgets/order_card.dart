import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_status.dart';
import '../../data/order_dto.dart';
import '../formatting/order_status_label.dart';
import 'order_item_thumbnails.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onOpen, this.actions = const [], this.footer});

  final OrderDto order;
  final VoidCallback onOpen;
  final List<Widget> actions;
  final Widget? footer;

  Color get _statusColor => switch (order.status) {
    OrderStatus.rejected || OrderStatus.cancelled => AmansiColors.danger,
    OrderStatus.delivered => AmansiColors.textMuted,
    _ => AmansiColors.primary,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    return AmansiTappable(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        decoration: BoxDecoration(
          color: AmansiColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AmansiColors.shimmerBase),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AmansiAvatar(
                  imageUrl: order.business.logoUrl,
                  size: 40,
                  backgroundColor: AmansiColors.surfaceMuted,
                  placeholder: AmansiIcons.restaurant,
                ),
                const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
                Expanded(
                  child: Text(
                    order.business.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                Flexible(
                  child: Text(
                    orderStatusLabel(l10n, order.status),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
            OrderItemThumbnails(lines: order.lines),
            const SizedBox(height: AmansiSpacing.s),
            Text(
              order.lines.map((line) => line.productName).join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted),
            ),
            const SizedBox(height: AmansiSpacing.s),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${order.total.format(localeName)} · ${l10n.orderItemsSummary(order.itemCount)}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                for (final (index, action) in actions.indexed) ...[
                  if (index > 0) const SizedBox(width: AmansiSpacing.s),
                  action,
                ],
              ],
            ),
            if (footer != null) ...[const SizedBox(height: AmansiSpacing.s), footer!],
          ],
        ),
      ),
    );
  }
}
