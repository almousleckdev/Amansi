import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/tip_dto.dart';

class TipHistoryTile extends StatelessWidget {
  const TipHistoryTile({super.key, required this.tip});

  final TipDto tip;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final when = DateFormat.yMMMd(locale.toString()).add_Hm().format((tip.capturedAt ?? tip.createdAt).toLocal());
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AmansiColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AmansiColors.shimmerBase),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AmansiSpacing.m),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip.businessName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tip.orderReference} · $when',
                    style: const TextStyle(fontSize: 12, color: AmansiColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AmansiSpacing.s),
            Text(
              tip.amount.format(locale.languageCode),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
