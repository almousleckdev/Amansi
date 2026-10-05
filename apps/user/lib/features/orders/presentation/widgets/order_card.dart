import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../formatting/order_status_label.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onOpen, required this.onOrderAgain});

  final OrderDto order;
  final VoidCallback onOpen;
  final VoidCallback onOrderAgain;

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
        decoration: BoxDecoration(color: AmansiColors.surface, borderRadius: BorderRadius.circular(16)),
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
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: AmansiSpacing.s),
                Flexible(
                  child: Text(
                    orderStatusLabel(l10n, order.status),
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AmansiSpacing.s + AmansiSpacing.xs),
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
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                AmansiButton(label: l10n.orderAgainAction, onPressed: onOrderAgain, secondary: true, compact: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
