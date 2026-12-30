import 'package:flutter/widgets.dart';

import '../adaptive/amansi_tappable.dart';
import '../icons/amansi_icon_data.dart';
import '../layout/amansi_row_trailing.dart';
import '../tokens/amansi_colors.dart';
import '../tokens/amansi_spacing.dart';
import 'amansi_icon_badge.dart';

class AmansiAmountTile extends StatelessWidget {
  const AmansiAmountTile({
    super.key,
    required this.icon,
    required this.title,
    required this.details,
    required this.amount,
    this.amountColor = AmansiColors.textPrimary,
    this.status,
    this.statusColor = AmansiColors.textMuted,
    this.onTap,
  });

  static const _badgeSize = 44.0;

  final AmansiIconData icon;
  final String title;
  final List<String> details;
  final String amount;
  final Color amountColor;
  final String? status;
  final Color statusColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s),
      child: Row(
        children: [
          AmansiIconBadge(icon: icon, size: _badgeSize),
          const SizedBox(width: AmansiSpacing.s + AmansiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AmansiColors.primary),
                ),
                for (final detail in details)
                  Text(detail, style: const TextStyle(fontSize: 13, color: AmansiColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: AmansiSpacing.s),
          AmansiRowTrailing(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: amountColor),
                ),
                if (status case final status?)
                  Text(
                    status,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: statusColor),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
