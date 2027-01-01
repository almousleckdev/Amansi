import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

class ClosedRow extends StatelessWidget {
  const ClosedRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.onTap,
    this.amountColor = AmansiColors.textPrimary,
  });

  final String title;
  final String subtitle;
  final String amount;
  final VoidCallback onTap;
  final Color amountColor;

  @override
  Widget build(BuildContext context) => AmansiTappable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AmansiSpacing.s + AmansiSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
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
            amount,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: amountColor),
          ),
          const AmansiIcon(AmansiIcons.chevronRight, size: 20, color: AmansiColors.textMuted),
        ],
      ),
    ),
  );
}
