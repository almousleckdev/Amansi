import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_dto.dart';
import '../formatting/order_status_label.dart';

class OrderDetailsHeader extends StatelessWidget {
  const OrderDetailsHeader({super.key, required this.order});

  final OrderDto order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeName = Localizations.localeOf(context).languageCode;
    final placed = DateFormat.yMMMd(localeName).add_Hm().format(order.placedAt.toLocal());
    return Row(
      children: [
        AmansiAvatar(
          imageUrl: order.business.logoUrl,
          size: 44,
          backgroundColor: AmansiColors.surfaceMuted,
          placeholder: AmansiIcons.restaurant,
        ),
        const SizedBox(width: AmansiSpacing.s + 4),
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
              Text(
                '${l10n.invoiceNumber(order.reference)} · $placed',
                style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
              ),
              Text(
                orderStatusLabel(l10n, order.status),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AmansiColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
